import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rider_app/core/design_system/tokens.dart';
import 'package:rider_app/core/error/app_exception.dart';
import 'package:rider_app/features/ride/data/mock/mock_data.dart';
import 'package:rider_app/features/ride/data/model/nearby_driver.dart';
import 'package:rider_app/features/ride/data/model/place.dart';
import 'package:rider_app/features/ride/data/repository/ride_repository.dart';
import 'package:rider_app/features/ride/logic/ride_controller.dart';
import 'package:rider_app/features/ride/ui/widgets/mock_map.dart';
import 'package:rider_app/features/ride/ui/widgets/ride_widgets.dart';

/// Free drivers around the rider, for the home map.
final nearbyDriversProvider = FutureProvider.autoDispose<List<NearbyDriver>>(
  (ref) => ref.watch(rideRepositoryProvider).nearbyDrivers(mockCurrentPlace.location),
);

/// Screen 2: map with nearby drivers and "Where to?".
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const _sheetHeight = 260.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nearby = ref.watch(nearbyDriversProvider);
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: MockMap(
              pickup: mockCurrentPlace.location,
              nearby: [for (final d in nearby.value ?? const <NearbyDriver>[]) d.location],
              bottomInset: _sheetHeight,
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _NearbyStatus(nearby: nearby, onRetry: () => ref.invalidate(nearbyDriversProvider)),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: MapSheet(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Where to?', style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 4),
                  Text('Pickup: ${mockCurrentPlace.name}', style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 14),
                  Material(
                    color: AkPalette.muted,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      key: const Key('where-to'),
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => context.push('/home/places'),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        child: Row(
                          children: [
                            Icon(Icons.search_rounded),
                            SizedBox(width: 10),
                            Text('Search destination', style: TextStyle(color: AkPalette.textSecondary)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final p in [mockPlaces[1], mockPlaces[2], mockPlaces[3]])
                        ActionChip(
                          avatar: const Icon(Icons.history_rounded, size: 16),
                          label: Text(p.name),
                          shape: const StadiumBorder(side: BorderSide(color: AkPalette.border)),
                          backgroundColor: AkPalette.background,
                          onPressed: () => _quickPick(context, ref, p),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _quickPick(BuildContext context, WidgetRef ref, Place destination) {
    ref.read(rideControllerProvider.notifier).estimate(mockCurrentPlace, destination);
    context.push('/home/ride');
  }
}

class _NearbyStatus extends StatelessWidget {
  const _NearbyStatus({required this.nearby, required this.onRetry});

  final AsyncValue<List<NearbyDriver>> nearby;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topLeft,
      child: switch (nearby) {
        AsyncData(:final value) when value.isEmpty => const _Pill(icon: Icons.info_outline, text: 'No drivers nearby right now'),
        AsyncData(:final value) => _Pill(icon: Icons.directions_car_filled_outlined, text: '${value.length} drivers nearby'),
        AsyncError(:final error) => GestureDetector(
          onTap: onRetry,
          child: _Pill(
            icon: Icons.refresh_rounded,
            text: error is AppException ? '${errorText(error)} Tap to retry.' : 'Couldn’t load drivers. Tap to retry.',
          ),
        ),
        _ => const _Pill(icon: Icons.more_horiz, text: 'Finding drivers nearby…'),
      },
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(maxWidth: 320),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: AkPalette.background,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: AkPalette.border),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16),
        const SizedBox(width: 6),
        Flexible(child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500))),
      ],
    ),
  );
}
