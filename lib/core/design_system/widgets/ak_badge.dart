import 'package:material_ui/material_ui.dart';
import 'package:rider_app/core/design_system/tokens.dart';

/// A small label, for example "Pro" or "beta".
class AkBadge extends StatelessWidget {
  const AkBadge({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.akSpacing.sm,
        vertical: context.akSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: context.akColors.tint,
        borderRadius: BorderRadius.circular(context.akRadius.pill),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }
}
