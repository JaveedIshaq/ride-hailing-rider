import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/error/app_exception.dart';
import 'package:rider_app/core/network/mock_ride_server.dart';
import 'package:rider_app/core/network/retry_interceptor.dart';
import 'package:rider_app/features/ride/domain/fare_calculator.dart';
import 'package:rider_app/features/ride/domain/ride_status.dart';

import '../../helpers/mock_backend.dart';

void main() {
  late MockBackend b;
  setUp(() => b = MockBackend());

  Future<String> book(String key) async => (await b.repository.createRide(
    pickup: pickup,
    destination: destination,
    category: RideCategory.mini,
    idempotencyKey: key,
  )).id;

  test('GET: 500 twice, then OK -> succeeds after 3 requests', () async {
    final id = await book('k');
    b.server.requests.clear();
    b.server.failNextRequests = 2;
    final ride = await b.repository.getRide(id);
    expect(ride.id, id);
    expect(b.count('GET', '/rides/$id'), 3);
  });

  test('gives up after 3 retries (4 requests in total)', () async {
    b.server.failure = MockFailure.offline;
    await expectLater(b.repository.getRide('x'), throwsA(isA<NetworkException>()));
    expect(b.server.requests, hasLength(4));
  });

  test('4xx is never retried', () async {
    final id = await book('k');
    b.server.saveRide(b.server.ride(id)!.copyWith(status: RideStatus.completed));
    b.server.requests.clear();
    await expectLater(b.repository.cancelRide(id), throwsA(isA<RideNotCancellableException>()));
    expect(b.server.requests, hasLength(1));
  });

  test('POST with Idempotency-Key: retried, and still only one ride', () async {
    b.server.failNextRequests = 2;
    await book('k');
    expect(b.count('POST', '/rides'), 3);
    expect(b.server.rideCount, 1);
  });

  test('POST without a key (cancel) is not retried on 500', () async {
    final id = await book('k');
    b.server.requests.clear();
    b.server.failNextRequests = 1;
    await expectLater(b.repository.cancelRide(id), throwsA(isA<ServerException>()));
    expect(b.server.requests, hasLength(1));
  });

  test('backoff doubles: 0.5 s, 1 s, 2 s (+ up to 20% jitter)', () {
    final r = RetryInterceptor(b.dio);
    for (final (attempt, ms) in [(0, 500), (1, 1000), (2, 2000)]) {
      final d = r.delayFor(attempt).inMilliseconds;
      expect(d, inInclusiveRange(ms, (ms * 1.2).round()));
    }
  });
}
