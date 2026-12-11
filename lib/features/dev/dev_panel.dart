import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rider_app/app/router.dart';
import 'package:rider_app/config/env.dart';
import 'package:rider_app/core/design_system/tokens.dart';
import 'package:rider_app/core/network/mock_ride_server.dart';
import 'package:rider_app/core/realtime/fake_ride_socket.dart';
import 'package:rider_app/core/realtime/ride_socket_provider.dart';
import 'package:rider_app/features/ride/domain/ride_status.dart';
import 'package:rider_app/features/ride/logic/ride_controller.dart';
import 'package:rider_app/features/ride/logic/ride_flow_state.dart';

/// A small "DEV" button (fake backend only) that opens switches for every
/// edge case, so reviewers can trigger each one in seconds. On in debug
/// builds; in release builds only with `--dart-define=DEV_PANEL=true`.
class DevPanelButton extends ConsumerWidget {
  const DevPanelButton({super.key});

  static bool get enabled => (kDebugMode || Env.devPanel) && Env.backend == Backend.fake;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      child: Align(
        alignment: Alignment.topRight,
        child: Padding(
          padding: const EdgeInsets.only(right: 8, top: 4),
          child: Material(
            color: AkPalette.ink.withValues(alpha: 0.75),
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              key: const Key('dev-panel-button'),
              borderRadius: BorderRadius.circular(8),
              onTap: () {
                // This button sits above the Navigator (MaterialApp.builder),
                // so open the sheet with the router's navigator context.
                final nav = ref.read(routerProvider).routerDelegate.navigatorKey.currentContext;
                if (nav == null) return;
                showModalBottomSheet<void>(
                  context: nav,
                  isScrollControlled: true,
                  builder: (_) => const DevPanel(),
                );
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                child: Text('DEV', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DevPanel extends ConsumerStatefulWidget {
  const DevPanel({super.key});

  @override
  ConsumerState<DevPanel> createState() => _DevPanelState();
}

class _DevPanelState extends ConsumerState<DevPanel> {
  @override
  Widget build(BuildContext context) {
    final failure = ref.watch(mockFailureProvider);
    final server = ref.watch(mockRideServerProvider);
    final scenario = server.simulator.scenario;
    final flow = ref.watch(rideControllerProvider);
    final active = flow is ActiveRide ? flow : null;
    final text = Theme.of(context).textTheme;

    void note(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Developer panel', style: text.titleLarge),
            Text('Fake backend only. Each switch shows one edge case.', style: text.bodySmall),
            const SizedBox(height: 16),
            Text('NETWORK (every request)', style: text.labelSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (f, label) in <(MockFailure?, String)>[
                  (null, 'Normal'),
                  (MockFailure.offline, 'Offline (#1)'),
                  (MockFailure.slow, 'Slow / timeout'),
                  (MockFailure.serverError, 'Server 500'),
                  (MockFailure.malformed, 'Malformed JSON (#6)'),
                ])
                  ChoiceChip(
                    label: Text(label),
                    selected: failure == f,
                    selectedColor: AkPalette.ink,
                    labelStyle: TextStyle(color: failure == f ? Colors.white : AkPalette.ink),
                    showCheckmark: false,
                    onSelected: (_) => ref.read(mockFailureProvider.notifier).set(f),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text('NEXT RIDE', style: text.labelSmall),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Driver cancels after accepting (#3)'),
              value: scenario.driverCancels,
              onChanged: (v) => setState(() => scenario.driverCancels = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Driver location stops for 15 s (#4)'),
              value: scenario.locationStops,
              onChanged: (v) => setState(() => scenario.locationStops = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Send late / duplicate events'),
              value: scenario.duplicateEvents,
              onChanged: (v) => setState(() => scenario.duplicateEvents = v),
            ),
            const SizedBox(height: 8),
            Text('ACTIVE RIDE', style: text.labelSmall),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: active == null
                  ? null
                  : () {
                      final socket = ref.read(rideSocketProvider);
                      if (socket is FakeRideSocket) socket.simulateDrop(const Duration(seconds: 6));
                      Navigator.pop(context);
                    },
              child: const Text('Drop live connection for 6 s'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: active == null
                  ? null
                  : () async {
                      final c = ref.read(rideControllerProvider.notifier);
                      Navigator.pop(context);
                      c.onAppPaused();
                      note('App "in background" for 8 s…');
                      await Future<void>.delayed(const Duration(seconds: 8));
                      await c.onAppResumed();
                    },
              child: const Text('Background the app for 8 s (#5)'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: active == null
                  ? null
                  : () {
                      // Completes on the server WITHOUT telling the app, so the
                      // rider can still tap Cancel and see the 409 handling.
                      final ride = server.ride(active.ride.id);
                      if (ride == null || ride.status.isFinal) return;
                      server.saveRide(ride.copyWith(
                        status: RideStatus.completed,
                        finalFare: ride.estimate.fare,
                      ));
                      Navigator.pop(context);
                      note('Completed on the server. Now tap "Cancel ride" (#7).');
                    },
              child: const Text('Complete ride on server silently (#7)'),
            ),
          ],
        ),
      ),
    );
  }
}
