import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Small saved values on the device (like "onboarding done").
/// main.dart loads it before the app starts and overrides this provider.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(
    'Override sharedPreferencesProvider in main.dart (or in the test).',
  ),
);
