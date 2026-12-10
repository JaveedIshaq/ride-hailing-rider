import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rider_app/app/app_ready.dart';
import 'package:rider_app/features/ride/logic/ride_controller.dart';
import 'package:rider_app/features/ride/logic/ride_flow_state.dart';
import 'package:rider_app/features/ride/ui/screens/active_ride_screen.dart';
import 'package:rider_app/features/ride/ui/screens/confirm_booking_screen.dart';
import 'package:rider_app/features/ride/ui/screens/home_screen.dart';
import 'package:rider_app/features/ride/ui/screens/place_picker_screen.dart';
import 'package:rider_app/features/ride/ui/screens/ride_options_screen.dart';
import 'package:rider_app/features/ride/ui/screens/ride_summary_screen.dart';
import 'package:rider_app/features/ride/ui/screens/splash_screen.dart';

/// Routes:
///   /               splash
///   /home           map + "Where to?"
///   /home/places    pickup & destination
///   /home/ride      categories, fare & ETA
///   /home/confirm   booking confirmation
///   /ride           active ride (searching / assigned / tracking)
///   /ride/summary   completed ride
///
/// State drives navigation: while a ride is active the app is always on
/// /ride (you can't book a second ride), and a completed ride always shows
/// the summary. A few redirect rules, tested, keep it consistent.
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh(ref);
  final router = GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) => redirectFor(
      location: state.matchedLocation,
      ready: ref.read(appReadyProvider),
      flow: ref.read(rideControllerProvider),
    ),
    routes: [
      GoRoute(path: '/', builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: '/home',
        builder: (_, _) => const HomeScreen(),
        routes: [
          GoRoute(path: 'places', builder: (_, _) => const PlacePickerScreen()),
          GoRoute(path: 'ride', builder: (_, _) => const RideOptionsScreen()),
          GoRoute(path: 'confirm', builder: (_, _) => const ConfirmBookingScreen()),
        ],
      ),
      GoRoute(
        path: '/ride',
        builder: (_, _) => const ActiveRideScreen(),
        routes: [GoRoute(path: 'summary', builder: (_, _) => const RideSummaryScreen())],
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

/// Pure redirect rules, easy to test. Null = stay.
String? redirectFor({required String location, required bool ready, required RideFlowState flow}) {
  if (!ready) return location == '/' ? null : '/';
  if (flow is ActiveRide) return location == '/ride' ? null : '/ride';
  if (flow is CompletedRide) return location == '/ride/summary' ? null : '/ride/summary';
  if (location == '/' || location.startsWith('/ride')) return '/home';
  return null;
}

/// Re-runs the redirect when readiness or the KIND of flow state changes
/// (not on every location tick).
class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(Ref ref) {
    ref.listen(appReadyProvider, (_, _) => notifyListeners());
    ref.listen(rideControllerProvider, (prev, next) {
      if (prev.runtimeType != next.runtimeType) notifyListeners();
    });
  }
}
