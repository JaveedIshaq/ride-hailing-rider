import 'package:material_ui/material_ui.dart';

/// Space between things. Screens read these from the theme, never hard-code
/// numbers, so every screen uses the same rhythm.
@immutable
class AkSpacing extends ThemeExtension<AkSpacing> {
  const AkSpacing({
    required this.xs,
    required this.sm,
    required this.md,
    required this.lg,
    required this.xl,
  });

  /// One set of sizes for the whole app.
  static const standard = AkSpacing(
    xs: 4,
    sm: 8,
    md: 16,
    lg: 24,
    xl: 32,
  );

  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;

  @override
  AkSpacing copyWith({
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
  }) {
    return AkSpacing(
      xs: xs ?? this.xs,
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      xl: xl ?? this.xl,
    );
  }

  @override
  AkSpacing lerp(covariant AkSpacing? other, double t) {
    if (other == null) return this;
    return AkSpacing(
      xs: xs + (other.xs - xs) * t,
      sm: sm + (other.sm - sm) * t,
      md: md + (other.md - md) * t,
      lg: lg + (other.lg - lg) * t,
      xl: xl + (other.xl - xl) * t,
    );
  }
}

/// Corner sizes. Reuse them on cards, buttons and fields.
@immutable
class AkRadius extends ThemeExtension<AkRadius> {
  const AkRadius({
    required this.sm,
    required this.md,
    required this.lg,
    required this.pill,
  });

  static const standard = AkRadius(
    sm: 8,
    md: 12,
    lg: 16,
    pill: 999,
  );

  final double sm;
  final double md;
  final double lg;
  final double pill;

  @override
  AkRadius copyWith({
    double? sm,
    double? md,
    double? lg,
    double? pill,
  }) {
    return AkRadius(
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      pill: pill ?? this.pill,
    );
  }

  @override
  AkRadius lerp(covariant AkRadius? other, double t) {
    if (other == null) return this;
    return AkRadius(
      sm: sm + (other.sm - sm) * t,
      md: md + (other.md - md) * t,
      lg: lg + (other.lg - lg) * t,
      pill: pill + (other.pill - pill) * t,
    );
  }
}

/// Extra colors derived from the theme's ColorScheme, so changing
/// AppConfig.seedColor changes them in both light and dark.
@immutable
class AkColors extends ThemeExtension<AkColors> {
  const AkColors({
    required this.tint,
    required this.surfaceAlt,
    required this.outlineSoft,
  });

  final Color tint;
  final Color surfaceAlt;
  final Color outlineSoft;

  @override
  AkColors copyWith({
    Color? tint,
    Color? surfaceAlt,
    Color? outlineSoft,
  }) {
    return AkColors(
      tint: tint ?? this.tint,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      outlineSoft: outlineSoft ?? this.outlineSoft,
    );
  }

  @override
  AkColors lerp(covariant AkColors? other, double t) {
    if (other == null) return this;
    return AkColors(
      tint: Color.lerp(tint, other.tint, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      outlineSoft: Color.lerp(outlineSoft, other.outlineSoft, t)!,
    );
  }
}

/// Short way to read the tokens from any widget.
extension AkThemeTokens on BuildContext {
  AkSpacing get akSpacing => Theme.of(this).extension<AkSpacing>()!;
  AkRadius get akRadius => Theme.of(this).extension<AkRadius>()!;
  AkColors get akColors => Theme.of(this).extension<AkColors>()!;
}

/// The black-and-white palette from devdocs/design-system.md (zinc greys,
/// no accent colour). State is shown with weight, fill, borders and icons,
/// so colour is never the only signal.
abstract final class AkPalette {
  static const ink = Color(0xFF09090B);
  static const background = Color(0xFFFFFFFF);
  static const surfaceAlt = Color(0xFFFAFAFA);
  static const muted = Color(0xFFF4F4F5);
  static const border = Color(0xFFE4E4E7);
  static const borderStrong = Color(0xFFD4D4D8);
  static const textSecondary = Color(0xFF52525B);
  static const disabled = Color(0xFF71717A);
  static const decorative = Color(0xFFA1A1AA);
}

/// Numbers (fares, distances, times, plates) use equal-width digits so they
/// don't jump while they change.
const akNumbers = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);
