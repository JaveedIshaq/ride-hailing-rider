import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rider_app/core/network/http_client.dart';
import 'package:rider_app/core/network/mock_ride_server.dart';
import 'package:rider_app/core/realtime/fake_ride_socket.dart';
import 'package:rider_app/core/realtime/ride_socket_provider.dart';
import 'package:rider_app/core/storage/shared_prefs.dart';
import 'package:rider_app/features/ride/logic/ride_controller.dart';
import 'package:rider_app/features/ride/logic/ride_flow_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_secure_storage.dart';

/// The whole ride stack wired with Riverpod: real controller, repository,
/// Dio, interceptors, MockRideServer with its driver simulator, and the
/// fake socket. Create it INSIDE fakeAsync so the simulator's timers obey
/// elapse().
class RideHarness {
  RideHarness(
    SharedPreferences prefs, {
    Duration staleAfter = const Duration(seconds: 10),
    MockRideServer? server,
  }) : server = server ?? MockRideServer(slowDelay: Duration.zero) {
    socket = FakeRideSocket(this.server);
    container = ProviderContainer(
      overrides: [
        mockRideServerProvider.overrideWithValue(this.server),
        sharedPreferencesProvider.overrideWithValue(prefs),
        rideSocketProvider.overrideWithValue(socket),
        locationStaleAfterProvider.overrideWithValue(staleAfter),
        httpClientProvider.overrideWith(
          (ref) => createHttpClient(
            baseUrl: 'https://mock.rider.local/api',
            storage: FakeSecureStorage('test-token'),
            adapter: this.server,
            retrySleep: (_) async {},
          ),
        ),
      ],
    );
    // Keep the controller alive for the whole test.
    container.listen(rideControllerProvider, (_, _) {});
  }

  final MockRideServer server;
  late final FakeRideSocket socket;
  late final ProviderContainer container;

  RideController get controller => container.read(rideControllerProvider.notifier);
  RideFlowState get state => container.read(rideControllerProvider);

  int count(String method, String pathEnd) => server.requests
      .where((r) => r.method == method && r.uri.path.endsWith(pathEnd))
      .length;

  void dispose() {
    container.dispose();
    server.dispose();
  }
}
