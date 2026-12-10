import 'package:dio/dio.dart';
import 'package:rider_app/core/network/http_client.dart';
import 'package:rider_app/core/network/mock_ride_server.dart';
import 'package:rider_app/features/ride/data/api/ride_api.dart';
import 'package:rider_app/features/ride/data/mock/mock_data.dart';
import 'package:rider_app/features/ride/data/repository/ride_repository.dart';

import 'fake_secure_storage.dart';

/// The real network stack (Dio + auth + retry + mapping) on top of the
/// in-app MockRideServer. Retries don't wait, so tests stay fast.
class MockBackend {
  MockBackend({String? token = 'test-token'})
    : server = MockRideServer(slowDelay: Duration.zero, autoDrive: false),
      storage = FakeSecureStorage(token) {
    dio = createHttpClient(
      baseUrl: 'https://mock.rider.local/api',
      storage: storage,
      adapter: server,
      retrySleep: (_) async {},
    );
    repository = RideRepository(RideApi(dio));
  }

  final MockRideServer server;
  final FakeSecureStorage storage;
  late final Dio dio;
  late final RideRepository repository;

  /// Requests that reached the server with this method and path end.
  int count(String method, String pathEnd) => server.requests
      .where((r) => r.method == method && r.uri.path.endsWith(pathEnd))
      .length;
}

final pickup = mockPlaces[0];
final destination = mockPlaces[1];
