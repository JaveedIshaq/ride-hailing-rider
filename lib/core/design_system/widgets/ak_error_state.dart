import 'package:material_ui/material_ui.dart';
import 'package:rider_app/core/design_system/tokens.dart';
import 'package:rider_app/core/design_system/widgets/ak_button.dart';

/// Shown when something failed. Always gives the user a way to try again.
class AkErrorState extends StatelessWidget {
  const AkErrorState({
    super.key,
    required this.message,
    this.retryLabel,
    this.onRetry,
  });

  final String message;
  final String? retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(context.akSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: Theme.of(context).colorScheme.error),
            SizedBox(height: context.akSpacing.md),
            Text(message, textAlign: TextAlign.center),
            if (retryLabel != null && onRetry != null) ...[
              SizedBox(height: context.akSpacing.md),
              AkButton(label: retryLabel!, onPressed: onRetry!),
            ],
          ],
        ),
      ),
    );
  }
}
