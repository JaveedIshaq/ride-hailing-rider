/// Which backend the app talks to.
/// fake: the in-app mock server (below Dio) and a simulated WebSocket. No keys.
/// rest: a real backend at [Env.apiBaseUrl] and [Env.wsUrl].
enum Backend { fake, rest }

/// Values read at build time from `--dart-define-from-file=.env`.
/// See .env.example. Every value may be empty: the fake backend needs none.
abstract final class Env {
  /// `fake` (default) or `rest`.
  static const _backend = String.fromEnvironment('BACKEND', defaultValue: 'fake');

  static Backend get backend => _backend == 'rest' ? Backend.rest : Backend.fake;

  /// Base URL of the REST API, ending in /api. Used by rest only.
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://mock.rider.local/api',
  );

  /// WebSocket URL for ride events. Used by rest only.
  static const wsUrl = String.fromEnvironment('WS_URL');

  /// Seconds without a driver location before the app shows "location delayed".
  static const locationStaleSeconds = int.fromEnvironment(
    'LOCATION_STALE_SECONDS',
    defaultValue: 10,
  );

  /// Shows the DEV edge-case panel outside debug builds, for the reviewer APK:
  /// `flutter build apk --dart-define=DEV_PANEL=true`.
  static const devPanel = bool.fromEnvironment('DEV_PANEL');
}
