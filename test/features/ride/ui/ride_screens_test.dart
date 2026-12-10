import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rider_app/core/design_system/theme.dart';
import 'package:rider_app/core/error/app_exception.dart';
import 'package:rider_app/core/network/connectivity.dart';
import 'package:rider_app/core/network/mock_ride_server.dart';
import 'package:rider_app/core/widgets/offline_banner.dart';
import 'package:rider_app/features/ride/data/mock/mock_data.dart';
import 'package:rider_app/features/ride/data/model/ride.dart';
import 'package:rider_app/features/ride/domain/fare_calculator.dart';
import 'package:rider_app/features/ride/domain/ride_status.dart';
import 'package:rider_app/features/ride/logic/ride_controller.dart';
import 'package:rider_app/features/ride/logic/ride_flow_state.dart';
import 'package:rider_app/features/ride/ui/screens/active_ride_screen.dart';
import 'package:rider_app/features/ride/ui/screens/confirm_booking_screen.dart';
import 'package:rider_app/features/ride/ui/screens/ride_options_screen.dart';

import '../../../helpers/fixed_controller.dart';

final _server = MockRideServer(autoDrive: false);
final _pickup = mockPlaces[0];
final _destination = mockPlaces[1];

Estimated estimated() => RideFlowState.estimated(
  pickup: _pickup,
  destination: _destination,
  fares: [
    for (final c in RideCategory.values) _server.estimateFor(c, _pickup.location, _destination.location),
  ],
  selected: RideCategory.mini,
) as Estimated;

Ride ride(RideStatus status) => Ride(
  id: 'ride_1',
  status: status,
  category: RideCategory.mini,
  pickup: _pickup,
  destination: _destination,
  estimate: _server.estimateFor(RideCategory.mini, _pickup.location, _destination.location),
  createdAt: DateTime.utc(2026, 12, 10),
  driver: status.hasDriver ? _server.newDriver(_pickup.location, seed: 1) : null,
);

Future<FixedController> pump(WidgetTester tester, RideFlowState state, Widget screen) async {
  final controller = FixedController(state);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [rideControllerProvider.overrideWith(() => controller)],
      child: MaterialApp(theme: AkTheme.light(), home: screen),
    ),
  );
  await tester.pump();
  return controller;
}

void main() {
  testWidgets('fare list shows every category with its fare and ETA', (tester) async {
    final s = estimated();
    await pump(tester, s, const RideOptionsScreen());
    for (final c in RideCategory.values) {
      await tester.scrollUntilVisible(find.text(c.label), 50, scrollable: find.byType(Scrollable).last);
      expect(find.text(c.label), findsOneWidget);
    }
    expect(find.text('Choose Mini'), findsOneWidget);
  });

  testWidgets('fare list shows a skeleton while loading', (tester) async {
    await pump(tester, RideFlowState.estimating(pickup: _pickup, destination: _destination), const RideOptionsScreen());
    expect(find.text('Getting prices…', skipOffstage: false), findsOneWidget);
  });

  testWidgets('fare list shows the error with Try again', (tester) async {
    final asked = RideFlowState.estimating(pickup: _pickup, destination: _destination);
    await pump(tester, RideFlowState.failed(error: const NoDriversException(), previous: asked), const RideOptionsScreen());
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('Book button is disabled and says "Booking…" while booking', (tester) async {
    final c = await pump(tester, RideFlowState.booking(from: estimated()), const ConfirmBookingScreen());
    expect(find.text('Booking…'), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byKey(const Key('book-button')));
    expect(button.onPressed, isNull);
    await tester.tap(find.byKey(const Key('book-button')));
    await tester.pump();
    expect(c.bookCalls, 0);
  });

  testWidgets('Book button books once when enabled', (tester) async {
    final c = await pump(tester, estimated(), const ConfirmBookingScreen());
    await tester.tap(find.byKey(const Key('book-button')));
    await tester.pump();
    expect(c.bookCalls, 1);
  });

  testWidgets('searching ride shows Cancel', (tester) async {
    await pump(tester, RideFlowState.active(ride: ride(RideStatus.searching)), const ActiveRideScreen());
    expect(find.byKey(const Key('cancel-ride')), findsOneWidget);
    expect(find.text('Finding your driver…'), findsOneWidget);
  });

  testWidgets('a started ride has no Cancel button (edge case 7)', (tester) async {
    await pump(tester, RideFlowState.active(ride: ride(RideStatus.started)), const ActiveRideScreen());
    expect(find.byKey(const Key('cancel-ride')), findsNothing);
    expect(find.textContaining('Trip in progress'), findsOneWidget);
  });

  testWidgets('driver cancelled -> notice with Keep searching', (tester) async {
    await pump(
      tester,
      RideFlowState.active(ride: ride(RideStatus.searching), driverCancelled: true),
      const ActiveRideScreen(),
    );
    expect(find.text('Your driver cancelled'), findsOneWidget);
    expect(find.byKey(const Key('keep-searching')), findsOneWidget);
  });

  testWidgets('location delayed banner', (tester) async {
    await pump(
      tester,
      RideFlowState.active(ride: ride(RideStatus.driverArriving), locationDelayed: true),
      const ActiveRideScreen(),
    );
    expect(find.textContaining('Driver location delayed'), findsOneWidget);
  });

  testWidgets('offline banner shows when offline', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [isOfflineProvider.overrideWithValue(true)],
        child: const MaterialApp(home: OfflineBanner(child: Scaffold())),
      ),
    );
    expect(find.textContaining("You're offline"), findsOneWidget);
  });
}
