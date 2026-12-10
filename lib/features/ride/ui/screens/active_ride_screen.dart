import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rider_app/core/design_system/tokens.dart';
import 'package:rider_app/core/error/app_exception.dart';
import 'package:rider_app/features/ride/data/model/ride.dart';
import 'package:rider_app/features/ride/domain/ride_status.dart';
import 'package:rider_app/features/ride/logic/ride_controller.dart';
import 'package:rider_app/features/ride/logic/ride_flow_state.dart';
import 'package:rider_app/features/ride/ui/widgets/mock_map.dart';
import 'package:rider_app/features/ride/ui/widgets/ride_widgets.dart';

/// Screens 6–8 in one route: searching, driver assigned, live tracking.
/// Socket events change the status many times, so the body follows the
/// state instead of pushing a route per status (a clean back stack).
///
/// Back button: never leaves a ride silently. Before the trip starts it asks
/// "Cancel this ride?"; during the trip it explains why it can't.
class ActiveRideScreen extends ConsumerWidget {
  const ActiveRideScreen({super.key});

  static const _sheetHeight = 300.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(rideControllerProvider);
    final controller = ref.read(rideControllerProvider.notifier);

    // One-off errors (e.g. "can't cancel") as a snackbar.
    ref.listen(rideControllerProvider, (prev, next) {
      if (next is ActiveRide && next.error != null && (prev is! ActiveRide || prev.error != next.error)) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(errorText(next.error!))));
        controller.clearError();
      }
    });

    if (state is! ActiveRide) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final ride = state.ride;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (ride.status.canCancel) {
          confirmCancel(context, controller);
        } else {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(const SnackBar(content: Text('Your trip is in progress.')));
        }
      },
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: MockMap(
                pickup: ride.pickup.location,
                destination: ride.destination.location,
                driver: ride.status.hasDriver ? state.driverPosition : null,
                dimDriver: state.locationDelayed,
                bottomInset: _sheetHeight,
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    if (state.connectionLost)
                      const InkBanner(icon: Icons.sync_problem_rounded, text: 'Reconnecting… updates may be late.'),
                    if (state.locationDelayed) ...[
                      if (state.connectionLost) const SizedBox(height: 8),
                      const InkBanner(
                        icon: Icons.location_disabled_rounded,
                        text: 'Driver location delayed. Showing the last known position.',
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: MapSheet(
                child: AnimatedSize(
                  duration: const Duration(milliseconds: 200),
                  alignment: Alignment.topCenter,
                  child: _Body(state: state, controller: controller),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> confirmCancel(BuildContext context, RideController controller) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Cancel this ride?'),
      content: const Text('Your driver will be told and the booking will end.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep ride')),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Cancel ride'),
        ),
      ],
    ),
  );
  if (ok ?? false) await controller.cancel();
}

class _Body extends StatelessWidget {
  const _Body({required this.state, required this.controller});

  final ActiveRide state;
  final RideController controller;

  @override
  Widget build(BuildContext context) {
    final ride = state.ride;
    final text = Theme.of(context).textTheme;
    final cancel = ride.status.canCancel
        ? OutlinedButton(
            key: const Key('cancel-ride'),
            onPressed: state.cancelling ? null : () => confirmCancel(context, controller),
            child: state.cancelling
                ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Cancel ride'),
          )
        : null;

    // Edge case 3: the driver cancelled; we're already searching again.
    if (state.driverCancelled && ride.status == RideStatus.searching) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const IconTile(icon: Icons.person_off_outlined, selected: true),
          const SizedBox(height: 12),
          Text('Your driver cancelled', style: text.titleLarge),
          const SizedBox(height: 4),
          Text("Don't worry, we're finding you another driver at the same price.", style: text.bodySmall),
          const SizedBox(height: 16),
          FilledButton(key: const Key('keep-searching'), onPressed: controller.keepSearching, child: const Text('Keep searching')),
          const SizedBox(height: 8),
          ?cancel,
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(_title(ride), style: text.titleLarge),
        const SizedBox(height: 4),
        Text(_subtitle(ride), style: text.bodySmall),
        const SizedBox(height: 14),
        if (ride.status.hasDriver && ride.driver != null) ...[
          DriverCard(driver: ride.driver!),
          const SizedBox(height: 14),
        ] else ...[
          const LinearProgressIndicator(minHeight: 3),
          const SizedBox(height: 16),
          RouteSummary(pickup: ride.pickup, destination: ride.destination),
          const SizedBox(height: 16),
        ],
        if (cancel != null)
          cancel
        else
          Row(
            children: [
              const Icon(Icons.lock_outline_rounded, size: 16, color: AkPalette.textSecondary),
              const SizedBox(width: 6),
              Text('Trip in progress · ${money(ride.estimate.fare)}', style: text.bodySmall),
            ],
          ),
      ],
    );
  }

  static String _title(Ride ride) => switch (ride.status) {
    RideStatus.requested || RideStatus.searching => 'Finding your driver…',
    RideStatus.driverAssigned => 'Driver assigned',
    RideStatus.driverArriving =>
      ride.driverEtaMinutes == null ? 'Driver on the way' : 'Arriving in ${ride.driverEtaMinutes} min',
    RideStatus.started => 'On the way to ${ride.destination.name}',
    RideStatus.completed => 'You have arrived',
    RideStatus.cancelled => 'Ride cancelled',
  };

  static String _subtitle(Ride ride) => switch (ride.status) {
    RideStatus.requested || RideStatus.searching => '${ride.category.label} · ${money(ride.estimate.fare)} · this usually takes under a minute',
    RideStatus.driverAssigned => 'Your driver accepted and will start driving to you shortly.',
    RideStatus.driverArriving => 'Meet your driver at ${ride.pickup.name}.',
    RideStatus.started => 'About ${ride.estimate.tripMinutes} min · ${ride.estimate.distanceKm.toStringAsFixed(1)} km',
    _ => '',
  };
}
