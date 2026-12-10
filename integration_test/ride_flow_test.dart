import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rider_app/app/app.dart';
import 'package:rider_app/core/network/mock_ride_server.dart';
import 'package:rider_app/core/storage/shared_prefs.dart';
import 'package:rider_app/features/ride/domain/ride_status.dart';
import 'package:rider_app/features/ride/logic/ride_controller.dart';
import 'package:rider_app/features/ride/logic/ride_flow_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Drives the real app on a simulator through a full ride and the main
/// edge states, taking a screenshot of each screen.
///
///   flutter drive --driver=test_driver/integration_test.dart \
///     --target=integration_test/ride_flow_test.dart -d SIMULATOR_ID
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('full ride with edge states', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    final server = container.read(mockRideServerProvider);
    RideFlowState flow() => container.read(rideControllerProvider);

    Future<void> shot(String name) async {
      await tester.pump(const Duration(milliseconds: 400));
      await binding.takeScreenshot(name);
    }

    Future<void> waitUntil(bool Function() done, {int seconds = 45}) async {
      final end = DateTime.now().add(Duration(seconds: seconds));
      while (!done()) {
        if (DateTime.now().isAfter(end)) fail('timed out');
        await Future<void>.delayed(const Duration(milliseconds: 200));
        await tester.pump();
      }
      await tester.pump(const Duration(milliseconds: 300));
    }

    Future<void> tap(Finder f) async {
      await tester.tap(f);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    RideStatus? status() => flow() is ActiveRide ? (flow() as ActiveRide).ride.status : null;

    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const RiderApp()));
    await tester.pump(const Duration(milliseconds: 300));
    await shot('01-splash');

    await waitUntil(() => find.text('6 drivers nearby').evaluate().isNotEmpty);
    await shot('02-home');

    await tap(find.byKey(const Key('where-to')));
    await tester.pump(const Duration(milliseconds: 500));
    await shot('03-pickup-destination');

    await tap(find.text('Giga Mall').last);
    await waitUntil(() => flow() is Estimated);
    await shot('04-ride-category-fare-eta');

    await tap(find.byKey(const Key('choose-category')));
    await shot('05-booking-confirmation');

    // Edge state: internet lost while booking.
    container.read(mockFailureProvider.notifier).set(MockFailure.offline);
    await tap(find.byKey(const Key('book-button')));
    await waitUntil(() => flow() is Failed);
    await shot('10a-edge-offline-booking');

    // Back online; Try again reuses the same Idempotency-Key.
    container.read(mockFailureProvider.notifier).set(null);
    server.simulator.scenario.locationStops = true;
    await tap(find.byKey(const Key('try-again')));
    await waitUntil(() => status() == RideStatus.searching);
    await shot('06-searching-driver');

    await waitUntil(() => status() == RideStatus.driverAssigned);
    await shot('07-driver-assigned');

    await waitUntil(() => status() == RideStatus.driverArriving);
    await tester.pump(const Duration(seconds: 1));
    await shot('08-live-tracking');

    await waitUntil(() => flow() is ActiveRide && (flow() as ActiveRide).locationDelayed);
    await shot('10b-edge-location-delayed');

    await waitUntil(() => status() == RideStatus.started, seconds: 60);
    await tester.pump(const Duration(seconds: 2));
    await shot('08b-trip-started');

    await waitUntil(() => flow() is CompletedRide, seconds: 60);
    await shot('09-ride-summary');

    // Edge state: driver cancels after accepting.
    await tap(find.byKey(const Key('done')));
    await waitUntil(() => find.text('Where to?').evaluate().isNotEmpty);
    server.simulator.scenario
      ..locationStops = false
      ..driverCancels = true;
    await tap(find.text('Centaurus Mall'));
    await waitUntil(() => flow() is Estimated);
    await tap(find.byKey(const Key('choose-category')));
    await tap(find.byKey(const Key('book-button')));
    await waitUntil(() => flow() is ActiveRide && (flow() as ActiveRide).driverCancelled);
    await shot('10c-edge-driver-cancelled');

    // Edge state: the dev panel.
    await tap(find.byKey(const Key('keep-searching')));
    await tap(find.byKey(const Key('dev-panel-button')));
    await tester.pump(const Duration(milliseconds: 500));
    await shot('10d-dev-panel');
  });
}
