import 'package:material_ui/material_ui.dart';
import 'package:rider_app/core/design_system/tokens.dart';

/// Busy state. Only use the label when the user needs to know what is loading.
class AkLoading extends StatelessWidget {
  const AkLoading({super.key, this.label});

  final String? label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          if (label != null) ...[
            SizedBox(height: context.akSpacing.md),
            Text(label!, textAlign: TextAlign.center),
          ],
        ],
      ),
    );
  }
}
