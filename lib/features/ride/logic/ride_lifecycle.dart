import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rider_app/features/ride/logic/ride_controller.dart';

/// Edge case 5: tells the ride controller when the app goes to the
/// background (drop the live connection) and comes back (resync with the
/// server, then listen again). Wraps the whole app once.
class RideLifecycle extends ConsumerStatefulWidget {
  const RideLifecycle({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<RideLifecycle> createState() => _RideLifecycleState();
}

class _RideLifecycleState extends ConsumerState<RideLifecycle> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(
      onPause: () => ref.read(rideControllerProvider.notifier).onAppPaused(),
      onResume: () => ref.read(rideControllerProvider.notifier).onAppResumed(),
    );
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
