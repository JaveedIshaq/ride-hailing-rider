import 'package:material_ui/material_ui.dart';
import 'package:rider_app/config/app_config.dart';
import 'package:rider_app/core/design_system/tokens.dart';

/// Builds the two themes from one seed color in [AppConfig].
/// Both themes carry the same tokens, so widgets work in light and dark.
abstract final class AkTheme {
  static ThemeData light(Color seed) => _build(seed, Brightness.light);

  static ThemeData dark(Color seed) => _build(seed, Brightness.dark);

  static ThemeData _build(Color seed, Brightness brightness) {
    final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
    final radius = AkRadius.standard;
    final colors = AkColors(
      tint: scheme.primaryContainer,
      surfaceAlt: scheme.surfaceContainerLow,
      outlineSoft: scheme.outlineVariant,
    );

    return ThemeData(
      colorScheme: scheme,
      fontFamily: AppConfig.fontFamily,
      extensions: <ThemeExtension<dynamic>>[
        AkSpacing.standard,
        radius,
        colors,
      ],
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius.sm),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: AkSpacing.standard.md,
          vertical: AkSpacing.standard.sm,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius.sm),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius.sm),
          ),
        ),
      ),
    );
  }
}
