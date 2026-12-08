import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keeps secret values on the device: the iOS Keychain, or encrypted storage
/// on Android. Use it for the sign-in token, never shared_preferences
/// (that is a plain file).
///
/// Tests replace it with a fake: `implements SecureStorage`.
class SecureStorage {
  SecureStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _tokenKey = 'auth_token';

  /// A copy in memory, so not every request reads the Keychain.
  String? _token;
  bool _loaded = false;

  /// The saved sign-in token, or null when signed out.
  Future<String?> readToken() async {
    if (!_loaded) {
      _token = await _storage.read(key: _tokenKey);
      _loaded = true;
    }
    return _token;
  }

  Future<void> writeToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
    _token = token;
    _loaded = true;
  }

  Future<void> deleteToken() async {
    await _storage.delete(key: _tokenKey);
    _token = null;
    _loaded = true;
  }
}

final secureStorageProvider = Provider<SecureStorage>((ref) => SecureStorage());
