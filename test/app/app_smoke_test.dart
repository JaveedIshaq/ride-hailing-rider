import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rider_app/app/app.dart';
import 'package:rider_app/core/storage/secure_storage.dart';
import 'package:rider_app/core/storage/shared_prefs.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_secure_storage.dart';

void main() {
  testWidgets('app boots: splash -> home with nearby drivers -> places', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = FakeSecureStorage();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          secureStorageProvider.overrideWithValue(storage),
        ],
        child: const RiderApp(),
      ),
    );
    expect(find.text('Rider'), findsOneWidget); // splash
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('Where to?'), findsOneWidget);
    expect(storage.token, startsWith('mock-token-')); // mock session created
    expect(find.text('6 drivers nearby'), findsOneWidget);

    await tester.tap(find.byKey(const Key('where-to')));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('Plan your ride'), findsOneWidget);
  });
}
