import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/app/app.dart';
import 'package:upahku/app/theme/app_theme.dart';
import 'package:upahku/core/widgets/money_input.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upahku/data/providers.dart';
import 'package:upahku/domain/models/pay_profile.dart';
import 'package:upahku/domain/models/user.dart';
import 'package:upahku/features/auth/viewmodel/auth_viewmodel.dart';

import 'support/fake_repositories.dart';

void main() {
  testWidgets('splash berlanjut ke cover saat pertama dibuka', (tester) async {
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

  testWidgets('pengguna yang sudah masuk dapat membuka tab Tagihan', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settings = FakeSettingsRepository(
      onboardingDone: true,
      notificationPermissionAsked: true,
      payProfile: const PayProfile(
        salary: 5357982,
        payday: 25,
        savingsPercent: 10,
      ),
    );
    final auth = FakeAuthRepository(
      currentUserValue: const User(
        id: 1,
        name: 'Dimas',
        email: 'dimas@email.com',
      ),
    );
    final container = ProviderContainer(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(settings),
        sharedPreferencesProvider.overrideWithValue(prefs),
        authRepositoryProvider.overrideWithValue(auth),
        expenseRepositoryProvider.overrideWithValue(FakeExpenseRepository()),
        billRepositoryProvider.overrideWithValue(FakeBillRepository()),
        nowProvider.overrideWithValue(() => DateTime(2026, 11, 25)),
      ],
    );
    addTearDown(container.dispose);
    await container.read(authControllerProvider).loadCurrentUser();

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const UpahKuApp()),
    );
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Akun'), findsOneWidget);
    await tester.tap(find.text('Tagihan'));
    await tester.pumpAndSettle();
    expect(find.text('November 2026'), findsOneWidget);
    expect(tester.takeException(), isNull);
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
