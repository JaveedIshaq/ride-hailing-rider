import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rider_app/app/router.dart';
import 'package:rider_app/config/app_config.dart';
import 'package:rider_app/core/design_system/theme.dart';
import 'package:rider_app/core/widgets/offline_banner.dart';
import 'package:rider_app/features/dev/dev_panel.dart';
import 'package:rider_app/features/ride/logic/ride_lifecycle.dart';

class RiderApp extends ConsumerWidget {
  const RiderApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AkTheme.light(),
      routerConfig: ref.watch(routerProvider),
      // Wrappers every screen gets, once: lifecycle handling, the offline
      // banner, and (debug + fake backend) the dev panel button.
      builder: (context, child) => RideLifecycle(
        child: OfflineBanner(
          child: Stack(
            children: [
              ?child,
              if (DevPanelButton.enabled) const DevPanelButton(),
            ],
          ),
        ),
      ),
    );
  }
}
