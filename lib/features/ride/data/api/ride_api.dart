import 'package:dio/dio.dart';
import 'package:rider_app/features/ride/data/model/fare_estimate.dart';
import 'package:rider_app/features/ride/data/model/lat_lng.dart';
import 'package:rider_app/features/ride/data/model/nearby_driver.dart';
import 'package:rider_app/features/ride/data/model/place.dart';
import 'package:rider_app/features/ride/data/model/ride.dart';
import 'package:rider_app/features/ride/domain/fare_calculator.dart';

/// The 5 ride endpoints. Its only job: method call -> HTTP request -> model.
/// No business rules, no retries, no error text (other layers do that).
///
/// The same class talks to the in-app MockRideServer (BACKEND=fake) and to a
/// real server (BACKEND=rest): only Dio's adapter and base URL change.
class RideApi {
  const RideApi(this._dio);

  final Dio _dio;

  static const idempotencyHeader = 'Idempotency-Key';

  /// POST /rides/estimate: one price per category.
  Future<List<FareEstimate>> estimate({
    required LatLng pickup,
    required LatLng destination,
  }) async {
    final res = await _dio.post<Object?>(
      'rides/estimate',
      data: {'pickup': pickup.toJson(), 'destination': destination.toJson()},
    );
    final list = _map(res.data)['estimates'] as List<dynamic>;
    return [for (final e in list) FareEstimate.fromJson(e as Map<String, dynamic>)];
  }

  /// POST /rides. [idempotencyKey] is the same for every try of one booking,
  /// so a retried request returns the same ride instead of a second one.
  Future<Ride> createRide({
    required Place pickup,
    required Place destination,
    required RideCategory category,
    required String idempotencyKey,
  }) async {
    final res = await _dio.post<Object?>(
      'rides',
      data: {
        'pickup': pickup.toJson(),
        'destination': destination.toJson(),
        'category': category.wire,
      },
      options: Options(headers: {idempotencyHeader: idempotencyKey}),
    );
    return Ride.fromJson(_map(res.data));
  }

  /// GET /rides/{id}: the server's current view of the ride.
  Future<Ride> getRide(String id) async {
    final res = await _dio.get<Object?>('rides/$id');
    return Ride.fromJson(_map(res.data));
  }

  /// POST /rides/{id}/cancel.
  Future<Ride> cancelRide(String id) async {
    final res = await _dio.post<Object?>('rides/$id/cancel');
    return Ride.fromJson(_map(res.data));
  }

  /// GET /drivers/nearby?lat=&lng=
  Future<List<NearbyDriver>> nearbyDrivers(LatLng around) async {
    final res = await _dio.get<Object?>(
      'drivers/nearby',
      queryParameters: {'lat': around.lat, 'lng': around.lng},
    );
    final list = _map(res.data)['drivers'] as List<dynamic>;
    return [for (final d in list) NearbyDriver.fromJson(d as Map<String, dynamic>)];
  }

  /// The body must be a JSON object. Anything else is a malformed answer:
  /// the cast throws TypeError, which becomes InvalidResponseException.
  static Map<String, dynamic> _map(Object? data) => data as Map<String, dynamic>;
}
