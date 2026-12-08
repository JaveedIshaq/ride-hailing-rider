import 'package:flutter/widgets.dart';

/// Your app's identity. Edit these values to make the app yours.
abstract final class AppConfig {
  static const appName = 'Rider';

  /// The main color. The whole color theme is built from it.
  static const seedColor = Color(0xFF0B7A5C);

  /// Font family from pubspec.yaml. null means the system font.
  static const String? fontFamily = null;

  static const privacyUrl = 'https://example.com/privacy';
  static const termsUrl = 'https://example.com/terms';
}
