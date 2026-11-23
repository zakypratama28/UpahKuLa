import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/app/app.dart';
import 'package:upahku/app/theme/app_theme.dart';
import 'package:upahku/core/widgets/money_input.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upahku/data/providers.dart';
import 'package:upahku/data/repositories/auth_repository.dart';

import 'support/fake_repositories.dart';

void main() {
  testWidgets('splash berlanjut ke cover saat pertama dibuka', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repository = FakeSettingsRepository();
    final auth = FakeAuthRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(repository),
          sharedPreferencesProvider.overrideWithValue(prefs),
          authRepositoryProvider.overrideWithValue(auth),
        ],
        child: const UpahKuApp(),
      ),
    );

    expect(find.text('UpahKu'), findsOneWidget);
    expect(find.text('Gajimu, sampai gajian.'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    expect(find.text('Mulai'), findsOneWidget);
    expect(find.text('Sudah punya akun? Masuk'), findsOneWidget);
  });

  testWidgets('MoneyInput memformat angka sambil mengetik', (tester) async {
    final controller = TextEditingController();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: MoneyInput(
            controller: controller,
            label: 'Gaji bersih per bulan',
            onChanged: (_) {},
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), '5357982');
    await tester.pump();

    expect(controller.text, '5.357.982');
    controller.dispose();
  });
}
