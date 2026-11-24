import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/app/theme/app_theme.dart';
import 'package:upahku/data/providers.dart';
import 'package:upahku/domain/models/fixed_cost.dart';
import 'package:upahku/domain/models/pay_profile.dart';
import 'package:upahku/features/calculator/view/calculator_view.dart';

import '../../../support/fake_repositories.dart';

void main() {
  testWidgets('kalkulator menampilkan biaya pinjaman dan hari uang aman', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final settings = FakeSettingsRepository(
      payProfile: const PayProfile(
        salary: 5357982,
        payday: 25,
        savingsPercent: 10,
      ),
      fixedCosts: const [
        FixedCost(name: 'Kos', type: FixedCostTypes.kos, amount: 1800000),
        FixedCost(
          name: 'Kiriman keluarga',
          type: FixedCostTypes.kiriman,
          amount: 500000,
        ),
        FixedCost(
          name: 'Cicilan',
          type: FixedCostTypes.cicilan,
          amount: 300000,
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(settings),
          expenseRepositoryProvider.overrideWithValue(FakeExpenseRepository()),
          nowProvider.overrideWithValue(() => DateTime(2026, 11, 25)),
        ],
        child: MaterialApp(theme: AppTheme.light, home: const CalculatorView()),
      ),
    );
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(3));
    await tester.enterText(fields.at(0), '1000000');
    await tester.enterText(fields.at(1), '1300000');
    await tester.enterText(fields.at(2), '14');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Rp300.000'), findsOneWidget);
    expect(find.text('30% dalam 14 hari'), findsOneWidget);
    expect(find.text('sekitar 782%'), findsOneWidget);
    expect(find.text('17,6 hari Uang Aman'), findsOneWidget);
  });
}
