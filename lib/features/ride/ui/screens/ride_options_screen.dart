import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rider_app/core/design_system/tokens.dart';
import 'package:rider_app/core/design_system/widgets/ak_error_state.dart';
import 'package:rider_app/core/error/app_exception.dart';
import 'package:rider_app/features/ride/data/model/fare_estimate.dart';
import 'package:rider_app/features/ride/domain/fare_calculator.dart';
import 'package:rider_app/features/ride/logic/ride_controller.dart';
import 'package:rider_app/features/ride/logic/ride_flow_state.dart';
import 'package:rider_app/features/ride/ui/widgets/mock_map.dart';
import 'package:rider_app/features/ride/ui/widgets/ride_widgets.dart';

/// Screen 4: ride categories with fare and driver ETA.
/// Loading -> skeleton rows; error -> message + Try again; data -> list.
class RideOptionsScreen extends ConsumerWidget {
  const RideOptionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(rideControllerProvider);
    final controller = ref.read(rideControllerProvider.notifier);

    final (pickup, destination) = switch (state) {
      Estimating(:final pickup, :final destination) => (pickup, destination),
      Estimated(:final pickup, :final destination) => (pickup, destination),
      Booking(:final from) => (from.pickup, from.destination),
      Failed(previous: Estimating(:final pickup, :final destination)) => (pickup, destination),
      _ => (null, null),
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Choose a ride')),
      body: Column(
        children: [
          SizedBox(
            height: 200,
            child: MockMap(pickup: pickup?.location, destination: destination?.location),
          ),
          Expanded(
            child: switch (state) {
              Estimating() => const _Skeleton(),
              Estimated() => _FareList(
                state: state,
                onSelect: controller.selectCategory,
              ),
              Failed(:final error) => AkErrorState(
                message: errorText(error),
                retryLabel: 'Try again',
                onRetry: controller.retry,
              ),
              _ => const Center(child: Text('Choose where you want to go.')),
            },
          ),
          if (state is Estimated)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: FilledButton(
                  key: const Key('choose-category'),
                  onPressed: () => context.push('/home/confirm'),
                  child: Text('Choose ${state.selected.label}'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FareList extends StatelessWidget {
  const _FareList({required this.state, required this.onSelect});

  final Estimated state;
  final void Function(RideCategory) onSelect;

  @override
  Widget build(BuildContext context) {
    final first = state.fares.first;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      children: [
        Text(
          '${first.distanceKm.toStringAsFixed(1)} km · about ${first.tripMinutes} min trip',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        for (final f in state.fares) ...[
          FareTile(fare: f, selected: f.category == state.selected, onTap: () => onSelect(f.category)),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

/// One category row. Selected = 2 px ink border and a filled icon tile.
class FareTile extends StatelessWidget {
  const FareTile({super.key, required this.fare, required this.selected, required this.onTap});

  final FareEstimate fare;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = fare.category;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AkPalette.surfaceAlt : AkPalette.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: selected ? AkPalette.ink : AkPalette.border, width: selected ? 2 : 1),
        ),
        child: InkWell(
          key: Key('fare-${c.wire}'),
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                IconTile(icon: categoryIcon(c), selected: selected),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c.label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                      Text(
                        '${fare.driverEtaMinutes} min away · ${c.seats} ${c.seats == 1 ? 'seat' : 'seats'}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Text(money(fare.fare), style: akNumbers.copyWith(fontWeight: FontWeight.w600, fontSize: 16)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
    children: [
      for (var i = 0; i < 4; i++)
        Container(
          height: 72,
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(color: AkPalette.muted, borderRadius: BorderRadius.circular(16)),
        ),
      const Center(child: Text('Getting prices…', style: TextStyle(color: AkPalette.textSecondary))),
    ],
  );
}
