import 'package:rider_app/core/storage/secure_storage.dart';

/// SecureStorage in memory, for tests. No Keychain needed.
class FakeSecureStorage implements SecureStorage {
  FakeSecureStorage([this.token]);

  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> writeToken(String token) async => this.token = token;

  @override
  Future<void> deleteToken() async => token = null;
}
