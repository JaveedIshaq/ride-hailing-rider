import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rider_app/core/design_system/tokens.dart';
import 'package:rider_app/features/ride/logic/ride_controller.dart';
import 'package:rider_app/features/ride/logic/ride_flow_state.dart';
import 'package:rider_app/features/ride/ui/widgets/ride_widgets.dart';

/// Screen 9: the completed ride with the final fare. Back = Done (home),
/// never back into tracking.
class RideSummaryScreen extends ConsumerWidget {
  const RideSummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(rideControllerProvider);
    final controller = ref.read(rideControllerProvider.notifier);
    if (state is! CompletedRide) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final ride = state.ride;
    final e = ride.estimate;
    final total = ride.finalFare ?? e.fare;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) controller.finishSummary();
      },
      child: Scaffold(
        backgroundColor: AkPalette.surfaceAlt,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const SizedBox(height: 12),
                  const Center(child: IconTile(icon: Icons.check_rounded, selected: true, size: 56)),
                  const SizedBox(height: 16),
                  Text('You have arrived', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 4),
                  Text(ride.destination.name, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 20),
                  Text(
                    money(total),
                    key: const Key('final-fare'),
                    textAlign: TextAlign.center,
                    style: akNumbers.copyWith(fontSize: 44, fontWeight: FontWeight.w700, letterSpacing: -1.5),
                  ),
                  const Text('Pay in cash', textAlign: TextAlign.center, style: TextStyle(color: AkPalette.textSecondary)),
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          AmountRow(label: 'Base fare', value: money(e.baseFare)),
                          AmountRow(label: 'Distance (${e.distanceKm.toStringAsFixed(1)} km)', value: money(e.distanceFare)),
                          AmountRow(label: 'Time (${e.tripMinutes} min)', value: money(e.timeFare)),
                          const Divider(height: 20),
                          AmountRow(label: 'Total', value: money(total), bold: true),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: RouteSummary(pickup: ride.pickup, destination: ride.destination),
                    ),
                  ),
                  if (ride.driver != null) ...[
                    const SizedBox(height: 12),
                    DriverCard(driver: ride.driver!),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(key: const Key('done'), onPressed: controller.finishSummary, child: const Text('Done')),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
