import 'package:material_ui/material_ui.dart';
import 'package:rider_app/core/design_system/tokens.dart';

/// A card with the app's padding and corner size.
class AkCard extends StatelessWidget {
  const AkCard({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = context.akRadius;
    final card = Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius.md),
      ),
      child: Padding(
        padding: EdgeInsets.all(context.akSpacing.md),
        child: child,
      ),
    );
    if (onTap == null) return card;
    return InkWell(onTap: onTap, borderRadius: BorderRadius.circular(radius.md), child: card);
  }
}
