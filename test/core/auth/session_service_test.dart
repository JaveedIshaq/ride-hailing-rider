import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/auth/session_service.dart';

import '../../helpers/fake_secure_storage.dart';

void main() {
  test('first launch creates and saves a token; later calls reuse it', () async {
    final storage = FakeSecureStorage();
    final session = SessionService(storage);
    final first = await session.ensureToken();
    expect(first, startsWith('mock-token-'));
    expect(storage.token, first);
    expect(await session.ensureToken(), first);
  });

  test('renewToken replaces the token', () async {
    final session = SessionService(FakeSecureStorage('old'));
    final fresh = await session.renewToken();
    expect(fresh, isNot('old'));
  });
}
