import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rider_app/core/storage/secure_storage.dart';
import 'package:uuid/uuid.dart';

/// Mock auth: no login screen. On first launch it creates a token and keeps
/// it in secure storage (Keychain / Android Keystore), never in
/// shared_preferences, which is a plain file.
///
/// The auth interceptor sends it on every request, and the server checks it.
/// Real login later only changes where the token comes from.
class SessionService {
  SessionService(this._storage, {this._uuid = const Uuid()});

  final SecureStorage _storage;
  final Uuid _uuid;

  /// The saved token, or a new one on first launch.
  Future<String> ensureToken() async {
    final saved = await _storage.readToken();
    if (saved != null && saved.isNotEmpty) return saved;
    final token = 'mock-token-${_uuid.v4()}';
    await _storage.writeToken(token);
    return token;
  }

  /// The server rejected the token (401): drop it and start a new session.
  /// A real app would try a refresh token first, then send the user to login.
  Future<String> renewToken() async {
    await _storage.deleteToken();
    return ensureToken();
  }
}

final sessionServiceProvider = Provider<SessionService>(
  (ref) => SessionService(ref.watch(secureStorageProvider)),
);
