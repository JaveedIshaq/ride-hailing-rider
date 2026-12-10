import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rider_app/core/network/mock_ride_simulator.dart';
import 'package:rider_app/core/realtime/ride_event.dart';
import 'package:rider_app/features/ride/data/model/driver.dart';
import 'package:rider_app/features/ride/data/model/fare_estimate.dart';
import 'package:rider_app/features/ride/data/model/lat_lng.dart';
import 'package:rider_app/features/ride/data/model/nearby_driver.dart';
import 'package:rider_app/features/ride/data/model/place.dart';
import 'package:rider_app/features/ride/data/model/ride.dart';
import 'package:rider_app/features/ride/domain/fare_calculator.dart';
import 'package:rider_app/features/ride/domain/ride_status.dart';

/// Failures the dev panel and tests can switch on.
enum MockFailure {
  /// Every request fails as if there is no internet (edge case 1).
  offline,

  /// Every request hangs, then times out (timeout + retry).
  slow,

  /// Every request gets 500 (retry, then a friendly error).
  serverError,

  /// Every request gets JSON in the wrong shape (edge case 6).
  malformed,
}

/// A fake ride server that lives INSIDE Dio, as its HttpClientAdapter.
///
/// Dio hands each request to its adapter, which normally sends it over the
/// network. This one answers from memory instead. Dio can't tell the
/// difference, so the auth and retry interceptors and the error mapping all
/// run for real, exactly as they would against the NestJS backend.
class MockRideServer implements HttpClientAdapter {
  MockRideServer({
    this.fares = const FareCalculator(),
    this.slowDelay = const Duration(seconds: 3),
    DateTime Function()? clock,
    math.Random? random,
    this.autoDrive = true,
    Duration tick = const Duration(seconds: 1),
  }) : _clock = clock ?? DateTime.now,
       _random = random ?? math.Random(7) {
    simulator = MockRideSimulator(this, tick: tick);
  }

  /// Moves new rides along (searching → … → completed). Off in data-layer
  /// tests, so rides stay where the test puts them.
  final bool autoDrive;

  /// The mock drivers.
  late final MockRideSimulator simulator;

  final FareCalculator fares;
  final DateTime Function() _clock;
  final math.Random _random;

  /// How long a request hangs in [MockFailure.slow] before timing out.
  Duration slowDelay;

  /// The failure that applies to every request, or null when all is well.
  MockFailure? failure;

  /// The next N requests get 500, then requests work again (for retry tests).
  int failNextRequests = 0;

  /// Every request that reached the server, so tests can count them.
  final requests = <RequestOptions>[];

  final _rides = <String, Ride>{};
  final _rideByKey = <String, String>{};
  int _nextId = 1;

  // ---- Ride store, shared with the fake WebSocket (it moves rides along) ----

  Ride? ride(String id) => _rides[id];

  void saveRide(Ride ride) => _rides[ride.id] = ride;

  /// How many rides exist (tests check "only one ride was created").
  int get rideCount => _rides.length;

  // ---- Events, read by FakeRideSocket (the server side of the WebSocket) ----

  final _events = StreamController<(String, RideEvent)>.broadcast();

  void emit(String rideId, RideEvent event) => _events.add((rideId, event));

  Stream<RideEvent> eventsFor(String rideId) =>
      _events.stream.where((e) => e.$1 == rideId).map((e) => e.$2);

  // ---- HttpClientAdapter ----

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);

    switch (failure) {
      case MockFailure.offline:
        throw DioException.connectionError(
          requestOptions: options,
          reason: 'Simulated: no internet',
          error: const SocketException('Simulated: no internet'),
        );
      case MockFailure.slow:
        await Future<void>.delayed(slowDelay);
        throw DioException.receiveTimeout(
          timeout: options.receiveTimeout ?? slowDelay,
          requestOptions: options,
        );
      case MockFailure.serverError:
        return _json(500, {'code': 'server_error', 'message': 'Simulated 500'});
      case MockFailure.malformed:
        return _json(200, {'id': 42, 'status': 'flying', 'oops': true});
      case null:
        break;
    }
    if (failNextRequests > 0) {
      failNextRequests--;
      return _json(500, {'code': 'server_error', 'message': 'Simulated 500'});
    }

    // Token auth (mock): every request must carry a bearer token.
    final auth = options.headers['Authorization'] as String?;
    if (auth == null || !auth.startsWith('Bearer ')) {
      return _json(401, {'code': 'unauthorized', 'message': 'Missing token'});
    }

    final path = _path(options);
    final method = options.method.toUpperCase();
    final body = _body(options);

    return switch ((method, path)) {
      ('POST', ['rides', 'estimate']) => _estimate(body),
      ('POST', ['rides']) => _create(options, body),
      ('GET', ['rides', final id]) => _get(id),
      ('POST', ['rides', final id, 'cancel']) => _cancel(id),
      ('GET', ['drivers', 'nearby']) => _nearby(options.uri.queryParameters),
      _ => _json(404, {'code': 'not_found', 'message': '$method ${path.join('/')}'}),
    };
  }

  @override
  void close({bool force = false}) {}

  void dispose() {
    simulator.dispose();
    _events.close();
  }

  // ---- Endpoints ----

  ResponseBody _estimate(Map<String, dynamic> body) {
    final LatLng pickup;
    final LatLng destination;
    try {
      pickup = LatLng.fromJson(body['pickup'] as Map<String, dynamic>);
      destination = LatLng.fromJson(body['destination'] as Map<String, dynamic>);
    } catch (_) {
      return _json(422, {'code': 'validation_failed', 'message': 'pickup and destination required'});
    }
    return _json(200, {
      'estimates': [
        for (final c in RideCategory.values) estimateFor(c, pickup, destination).toJson(),
      ],
    });
  }

  ResponseBody _create(RequestOptions options, Map<String, dynamic> body) {
    final key = _header(options, 'Idempotency-Key');
    if (key == null || key.isEmpty) {
      return _json(422, {'code': 'validation_failed', 'message': 'Idempotency-Key header required'});
    }
    // Seen this key before: return the ride it created, create nothing.
    final existingId = _rideByKey[key];
    if (existingId != null) return _json(200, _rides[existingId]!.toJson());

    final Place pickup;
    final Place destination;
    final RideCategory category;
    try {
      pickup = Place.fromJson(body['pickup'] as Map<String, dynamic>);
      destination = Place.fromJson(body['destination'] as Map<String, dynamic>);
      category = RideCategory.fromWire(body['category'] as String);
    } catch (_) {
      return _json(422, {'code': 'validation_failed', 'message': 'Bad ride request'});
    }

    final ride = Ride(
      id: 'ride_${_nextId++}',
      status: RideStatus.requested,
      category: category,
      pickup: pickup,
      destination: destination,
      estimate: estimateFor(category, pickup.location, destination.location),
      createdAt: _clock().toUtc(),
    );
    _rides[ride.id] = ride;
    _rideByKey[key] = ride.id;
    if (autoDrive) simulator.start(ride);
    return _json(201, ride.toJson());
  }

  ResponseBody _get(String id) {
    final ride = _rides[id];
    if (ride == null) return _json(404, {'code': 'ride_not_found', 'message': 'No ride $id'});
    return _json(200, ride.toJson());
  }

  ResponseBody _cancel(String id) {
    final ride = _rides[id];
    if (ride == null) return _json(404, {'code': 'ride_not_found', 'message': 'No ride $id'});
    // Cancelling twice is harmless: the ride is already cancelled.
    if (ride.status == RideStatus.cancelled) return _json(200, ride.toJson());
    if (!ride.status.canCancel) {
      return _json(409, {
        'code': 'ride_not_cancellable',
        'message': 'Ride is ${ride.status.wire}',
      });
    }
    final cancelled = ride.copyWith(status: RideStatus.cancelled);
    _rides[id] = cancelled;
    return _json(200, cancelled.toJson());
  }

  ResponseBody _nearby(Map<String, String> query) {
    final lat = double.tryParse(query['lat'] ?? '');
    final lng = double.tryParse(query['lng'] ?? '');
    if (lat == null || lng == null) {
      return _json(422, {'code': 'validation_failed', 'message': 'lat and lng required'});
    }
    final drivers = [
      for (var i = 0; i < 6; i++)
        NearbyDriver(
          id: 'near_$i',
          category: RideCategory.values[i % RideCategory.values.length],
          location: LatLng(
            lat: lat + (_random.nextDouble() - 0.5) * 0.02,
            lng: lng + (_random.nextDouble() - 0.5) * 0.02,
          ),
        ).toJson(),
    ];
    return _json(200, {'drivers': drivers});
  }

  // ---- Helpers (public ones are used by the fake WebSocket too) ----

  /// The price for one category, with the same calculator the app uses.
  FareEstimate estimateFor(RideCategory category, LatLng from, LatLng to) {
    final km = from.distanceTo(to);
    final minutes = fares.tripMinutes(km);
    final f = fares.fare(category: category, distanceKm: km, durationMinutes: minutes);
    return FareEstimate(
      category: category,
      fare: f.total,
      baseFare: f.base,
      distanceFare: f.distance,
      timeFare: f.time,
      distanceKm: double.parse(km.toStringAsFixed(1)),
      tripMinutes: minutes,
      driverEtaMinutes: switch (category) {
        RideCategory.bike => 2,
        RideCategory.mini => 4,
        RideCategory.goAc => 5,
        RideCategory.business => 7,
      },
    );
  }

  /// A made-up driver starting a little away from [near].
  Driver newDriver(LatLng near, {required int seed}) {
    const names = ['Imran Khan', 'Ali Raza', 'Usman Tariq', 'Bilal Ahmed', 'Hamza Sheikh'];
    const cars = ['Suzuki Alto', 'Toyota Corolla', 'Honda City', 'Suzuki Cultus', 'Toyota Yaris'];
    const colors = ['White', 'Silver', 'Black', 'Grey', 'Blue'];
    final i = seed % names.length;
    return Driver(
      id: 'drv_$seed',
      name: names[i],
      rating: 4.6 + (seed % 4) / 10,
      carModel: cars[i],
      carColor: colors[i],
      plate: 'RIR-${1000 + seed * 37 % 9000}',
      location: LatLng(lat: near.lat + 0.012, lng: near.lng - 0.010),
    );
  }

  static List<String> _path(RequestOptions options) {
    final segments = options.uri.pathSegments.where((s) => s.isNotEmpty).toList();
    final api = segments.indexOf('api');
    return api == -1 ? segments : segments.sublist(api + 1);
  }

  static Map<String, dynamic> _body(RequestOptions options) {
    final data = options.data;
    if (data is Map<String, dynamic>) return data;
    if (data is String && data.isNotEmpty) {
      final decoded = jsonDecode(data);
      if (decoded is Map<String, dynamic>) return decoded;
    }
    return const {};
  }

  static String? _header(RequestOptions options, String name) {
    for (final e in options.headers.entries) {
      if (e.key.toLowerCase() == name.toLowerCase()) return e.value?.toString();
    }
    return null;
  }

  static ResponseBody _json(int status, Object body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

/// The one mock server of the app (fake mode). The dev panel and the fake
/// WebSocket use the same instance.
final mockRideServerProvider = Provider<MockRideServer>((ref) {
  final server = MockRideServer();
  ref.onDispose(server.dispose);
  return server;
});

/// The failure switched on in the dev panel. Writes it into the mock server
/// and lets the UI (offline banner) react to it.
class MockFailureNotifier extends Notifier<MockFailure?> {
  @override
  MockFailure? build() => null;

  void set(MockFailure? failure) {
    ref.read(mockRideServerProvider).failure = failure;
    state = failure;
  }
}

final mockFailureProvider = NotifierProvider<MockFailureNotifier, MockFailure?>(
  MockFailureNotifier.new,
);
