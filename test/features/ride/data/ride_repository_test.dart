import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/error/app_exception.dart';
import 'package:rider_app/core/network/mock_ride_server.dart';
import 'package:rider_app/features/ride/domain/fare_calculator.dart';
import 'package:rider_app/features/ride/domain/ride_status.dart';

import '../../../helpers/mock_backend.dart';

void main() {
  late MockBackend b;
  setUp(() => b = MockBackend());

  Future<String> book([String key = 'key-1']) async => (await b.repository.createRide(
    pickup: pickup,
    destination: destination,
    category: RideCategory.mini,
    idempotencyKey: key,
  )).id;

  group('happy path', () {
    test('estimate returns one fare per category', () async {
      final fares = await b.repository.estimate(
        pickup: pickup.location,
        destination: destination.location,
      );
      expect(fares.map((f) => f.category), RideCategory.values);
      expect(fares.every((f) => f.fare > 0), isTrue);
    });

    test('create ride returns a requested ride and sends the key + token', () async {
      final ride = await b.repository.createRide(
        pickup: pickup,
        destination: destination,
        category: RideCategory.mini,
        idempotencyKey: 'key-1',
      );
      expect(ride.status, RideStatus.requested);
      final req = b.server.requests.last;
      expect(req.headers['Idempotency-Key'], 'key-1');
      expect(req.headers['Authorization'], 'Bearer test-token');
    });

    test('nearby drivers', () async {
      expect(await b.repository.nearbyDrivers(pickup.location), hasLength(6));
    });
  });

  group('idempotent create (no duplicate booking)', () {
    test('same key twice -> same ride, one ride stored', () async {
      final first = await book('same');
      final second = await book('same');
      expect(second, first);
      expect(b.server.rideCount, 1);
    });

    test('different keys -> two rides', () async {
      await book('a');
      await book('b');
      expect(b.server.rideCount, 2);
    });
  });

  group('cancel rules', () {
    test('cancel a searching ride -> cancelled', () async {
      final id = await book();
      final r = b.server.ride(id)!;
      b.server.saveRide(r.copyWith(status: RideStatus.searching));
      expect((await b.repository.cancelRide(id)).status, RideStatus.cancelled);
    });

    test('cancel twice is harmless', () async {
      final id = await book();
      await b.repository.cancelRide(id);
      expect((await b.repository.cancelRide(id)).status, RideStatus.cancelled);
    });

    test('cancel a completed ride -> RideNotCancellableException', () async {
      final id = await book();
      b.server.saveRide(b.server.ride(id)!.copyWith(status: RideStatus.completed));
      await expectLater(
        b.repository.cancelRide(id),
        throwsA(isA<RideNotCancellableException>()),
      );
    });
  });

  group('error mapping', () {
    test('no token -> UnauthorizedException', () async {
      b = MockBackend(token: null);
      await expectLater(b.repository.getRide('x'), throwsA(isA<UnauthorizedException>()));
    });

    test('unknown ride -> RideNotFoundException', () async {
      await expectLater(b.repository.getRide('nope'), throwsA(isA<RideNotFoundException>()));
    });

    test('offline -> NetworkException', () async {
      b.server.failure = MockFailure.offline;
      await expectLater(b.repository.getRide('x'), throwsA(isA<NetworkException>()));
    });

    test('slow (timeout) -> NetworkException', () async {
      b.server.failure = MockFailure.slow;
      await expectLater(b.repository.getRide('x'), throwsA(isA<NetworkException>()));
    });

    test('500 -> ServerException', () async {
      b.server.failure = MockFailure.serverError;
      await expectLater(b.repository.getRide('x'), throwsA(isA<ServerException>()));
    });

    test('malformed JSON -> InvalidResponseException, not a crash', () async {
      b.server.failure = MockFailure.malformed;
      await expectLater(b.repository.getRide('x'), throwsA(isA<InvalidResponseException>()));
      await expectLater(
        b.repository.estimate(pickup: pickup.location, destination: destination.location),
        throwsA(isA<InvalidResponseException>()),
      );
    });
  });
}
