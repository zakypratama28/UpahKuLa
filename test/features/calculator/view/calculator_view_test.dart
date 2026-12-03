import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/app/theme/app_theme.dart';
import 'package:upahku/domain/models/fixed_cost.dart';
import 'package:upahku/domain/models/pay_profile.dart';
import 'package:upahku/features/calculator/view/calculator_view.dart';

import '../../../support/fake_repositories.dart';
import '../../../support/test_harness.dart';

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
    final harness = await TestHarness.create(
      now: DateTime(2026, 11, 25),
      settings: settings,
    );
    await tester.pumpWidget(
      testScreen(harness, const CalculatorView(), theme: AppTheme.light),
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
