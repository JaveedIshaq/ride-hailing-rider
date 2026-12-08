import 'package:material_ui/material_ui.dart';
import 'package:rider_app/core/design_system/tokens.dart';

/// One row on the settings screen: icon, label and a control on the end.
class AkSettingsRow extends StatelessWidget {
  const AkSettingsRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: trailing,
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(
        horizontal: context.akSpacing.md,
        vertical: context.akSpacing.xs,
      ),
    );
  }
}
