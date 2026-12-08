import 'package:material_ui/material_ui.dart';

/// A small choice that can be turned on and off.
class AkChip extends StatelessWidget {
  const AkChip({
    super.key,
    required this.label,
    required this.selected,
    this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: onPressed == null ? null : (_) => onPressed!(),
    );
  }
}
