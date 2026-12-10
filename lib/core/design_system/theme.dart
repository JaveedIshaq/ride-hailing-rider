import 'package:material_ui/material_ui.dart';
import 'package:rider_app/config/app_config.dart';
import 'package:rider_app/core/design_system/tokens.dart';

/// The rider app theme: black and white, minimal (Swiss style).
/// Borders instead of shadows; 56 px black primary buttons.
abstract final class AkTheme {
  static const radius = AkRadius(sm: 12, md: 14, lg: 16, pill: 999);

  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: AkPalette.ink,
      onPrimary: Colors.white,
      secondary: AkPalette.textSecondary,
      onSecondary: Colors.white,
      surface: AkPalette.background,
      onSurface: AkPalette.ink,
      onSurfaceVariant: AkPalette.textSecondary,
      surfaceContainerLowest: AkPalette.background,
      surfaceContainerLow: AkPalette.surfaceAlt,
      surfaceContainer: AkPalette.muted,
      surfaceContainerHigh: AkPalette.muted,
      surfaceContainerHighest: AkPalette.muted,
      outline: AkPalette.borderStrong,
      outlineVariant: AkPalette.border,
      error: AkPalette.ink,
      onError: Colors.white,
    );
    const colors = AkColors(
      tint: AkPalette.muted,
      surfaceAlt: AkPalette.surfaceAlt,
      outlineSoft: AkPalette.border,
    );
    final base = ThemeData(colorScheme: scheme, fontFamily: AppConfig.fontFamily);
    final text = base.textTheme.apply(bodyColor: AkPalette.ink, displayColor: AkPalette.ink);

    return base.copyWith(
      scaffoldBackgroundColor: AkPalette.background,
      extensions: const <ThemeExtension<dynamic>>[AkSpacing.standard, radius, colors],
      textTheme: text.copyWith(
        headlineMedium: text.headlineMedium?.copyWith(fontSize: 28, fontWeight: FontWeight.w600, letterSpacing: -0.8),
        headlineSmall: text.headlineSmall?.copyWith(fontSize: 24, fontWeight: FontWeight.w600, letterSpacing: -0.6),
        titleLarge: text.titleLarge?.copyWith(fontSize: 20, fontWeight: FontWeight.w600, letterSpacing: -0.4),
        titleMedium: text.titleMedium?.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
        bodyLarge: text.bodyLarge?.copyWith(fontSize: 15),
        bodyMedium: text.bodyMedium?.copyWith(fontSize: 15),
        bodySmall: text.bodySmall?.copyWith(fontSize: 13, color: AkPalette.textSecondary),
        labelSmall: text.labelSmall?.copyWith(fontSize: 12, color: AkPalette.textSecondary, letterSpacing: 0.2),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AkPalette.background,
        foregroundColor: AkPalette.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      dividerTheme: const DividerThemeData(color: AkPalette.border, thickness: 1, space: 1),
      cardTheme: CardThemeData(
        color: AkPalette.background,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius.lg),
          side: const BorderSide(color: AkPalette.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AkPalette.muted,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius.sm),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius.sm),
          borderSide: const BorderSide(color: AkPalette.ink, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: const TextStyle(color: AkPalette.disabled),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          backgroundColor: AkPalette.ink,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AkPalette.disabled,
          disabledForegroundColor: Colors.white,
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius.md)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          foregroundColor: AkPalette.ink,
          side: const BorderSide(color: AkPalette.borderStrong),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius.md)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AkPalette.ink,
          textStyle: const TextStyle(fontWeight: FontWeight.w600, decoration: TextDecoration.underline),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AkPalette.ink,
        linearTrackColor: AkPalette.muted,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AkPalette.ink,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius.sm)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AkPalette.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AkPalette.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      ),
    );
  }
}
