import 'package:material_ui/material_ui.dart';

/// The app's main button. Used on every screen so buttons look the same.
class AkButton extends StatelessWidget {
  const AkButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final button = FilledButton(
      onPressed: busy ? null : onPressed,
      child: busy
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(label),
    );
    if (!expand) return button;
    return SizedBox(width: double.infinity, child: button);
  }
}

/// A quieter button for secondary actions.
class AkOutlinedButton extends StatelessWidget {
  const AkOutlinedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final button = OutlinedButton(onPressed: onPressed, child: Text(label));
    if (!expand) return button;
    return SizedBox(width: double.infinity, child: button);
  }
}

/// A button that looks like a link, for example "Create account".
class AkTextButton extends StatelessWidget {
  const AkTextButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    child: Text(label),
  );
}
