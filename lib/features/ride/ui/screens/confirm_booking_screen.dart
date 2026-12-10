import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rider_app/core/design_system/tokens.dart';
import 'package:rider_app/core/error/app_exception.dart';
import 'package:rider_app/core/widgets/keyboard.dart';
import 'package:rider_app/features/ride/logic/ride_controller.dart';
import 'package:rider_app/features/ride/logic/ride_flow_state.dart';
import 'package:rider_app/features/ride/ui/widgets/ride_widgets.dart';

/// Screen 5: booking confirmation. The Book button is disabled with
/// "Booking…" while the request is in flight (edge case 2), and a failure
/// shows the reason with Try again, which reuses the same Idempotency-Key.
/// On success the router moves to the ride screen by itself.
class ConfirmBookingScreen extends ConsumerWidget {
  const ConfirmBookingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(rideControllerProvider);
    final controller = ref.read(rideControllerProvider.notifier);

    final Estimated? trip = switch (state) {
      Estimated() => state,
      Booking(:final from) => from,
      Failed(previous: Booking(:final from)) => from,
      _ => null,
    };
    if (trip == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('Choose a ride first.')));
    }
    final fare = trip.selectedFare;
    final booking = state is Booking;
    final failed = state is Failed ? state : null;

    return PopScope(
      canPop: !booking, // don't leave while the booking request is in flight
      child: Scaffold(
        backgroundColor: AkPalette.surfaceAlt,
        appBar: AppBar(title: const Text('Confirm booking'), backgroundColor: AkPalette.surfaceAlt),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: RouteSummary(pickup: trip.pickup, destination: trip.destination),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconTile(icon: categoryIcon(fare.category), selected: true),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(fare.category.label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                              Text('Driver ${fare.driverEtaMinutes} min away', style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 8),
                    AmountRow(label: 'Base fare', value: money(fare.baseFare)),
                    AmountRow(label: 'Distance (${fare.distanceKm.toStringAsFixed(1)} km)', value: money(fare.distanceFare)),
                    AmountRow(label: 'Time (${fare.tripMinutes} min)', value: money(fare.timeFare)),
                    const SizedBox(height: 4),
                    AmountRow(label: 'Total', value: money(fare.fare), bold: true),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Card(
              child: ListTile(
                leading: Icon(Icons.payments_outlined),
                title: Text('Cash', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('Pay the driver at the end of the trip'),
              ),
            ),
            if (failed != null) ...[
              const SizedBox(height: 12),
              InkBanner(icon: Icons.error_outline_rounded, text: errorText(failed.error)),
            ],
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: failed != null
                ? Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(onPressed: controller.dismissError, child: const Text('Back')),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: FilledButton(
                          key: const Key('try-again'),
                          onPressed: () {
                            hideKeyboard();
                            controller.retry();
                          },
                          child: const Text('Try again'),
                        ),
                      ),
                    ],
                  )
                : BookButton(
                    label: 'Book ${fare.category.label} · ${money(fare.fare)}',
                    busy: booking,
                    onPressed: () {
                      hideKeyboard(); // first, before any await
                      controller.book();
                    },
                  ),
          ),
        ),
      ),
    );
  }
}

/// Disabled with a spinner and "Booking…" while busy, so repeated taps do nothing.
class BookButton extends StatelessWidget {
  const BookButton({super.key, required this.label, required this.busy, required this.onPressed});

  final String label;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      key: const Key('book-button'),
      onPressed: busy ? null : onPressed,
      child: busy
          ? const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
                SizedBox(width: 12),
                Text('Booking…'),
              ],
            )
          : Text(label),
    );
  }
}
