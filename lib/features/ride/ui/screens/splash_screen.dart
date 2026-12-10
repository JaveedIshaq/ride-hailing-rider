import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rider_app/app/app_ready.dart';
import 'package:rider_app/core/auth/session_service.dart';
import 'package:rider_app/core/design_system/tokens.dart';
import 'package:rider_app/features/ride/logic/ride_controller.dart';

/// Screen 1. Creates the mock session token, then continues an active ride
/// if the app was killed during one. The router moves on when ready.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final minTime = Future<void>.delayed(const Duration(milliseconds: 900));
    try {
      await ref.read(sessionServiceProvider).ensureToken();
      await ref.read(rideControllerProvider.notifier).restore();
    } catch (_) {
      // Keychain or network trouble: start fresh; the next request will tell.
    }
    await minTime;
    if (mounted) ref.read(appReadyProvider.notifier).ready();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AkPalette.ink,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.directions_car_filled_rounded, color: Colors.white, size: 56),
            SizedBox(height: 16),
            Text('Rider', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -1)),
            SizedBox(height: 32),
            SizedBox.square(dimension: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
          ],
        ),
      ),
    );
  }
}
