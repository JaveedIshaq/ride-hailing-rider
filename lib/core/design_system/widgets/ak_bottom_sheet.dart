import 'package:material_ui/material_ui.dart';
import 'package:rider_app/core/design_system/tokens.dart';

/// A sheet with the app's padding. Use it for short choices, not whole screens.
class AkBottomSheet extends StatelessWidget {
  const AkBottomSheet({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(context.akSpacing.lg),
        child: child,
      ),
    );
  }
}

/// Opens a sheet that uses [AkBottomSheet].
Future<T?> showAkBottomSheet<T>({
  required BuildContext context,
  required Widget child,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    builder: (_) => AkBottomSheet(child: child),
  );
}
