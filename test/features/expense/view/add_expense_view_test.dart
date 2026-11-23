import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/app/theme/app_theme.dart';
import 'package:upahku/data/providers.dart';
import 'package:upahku/domain/models/expense.dart';
import 'package:upahku/domain/models/fixed_cost.dart';
import 'package:upahku/domain/models/pay_profile.dart';
import 'package:upahku/features/expense/view/add_expense_view.dart';

import '../../../support/fake_repositories.dart';

void main() {
  testWidgets('catat memperbarui sisa uang aman setelah nominal diisi', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final today = DateTime(2026, 11, 25);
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
    final expenses = FakeExpenseRepository(
      initialExpenses: [
        Expense(
          id: 1,
          date: today,
          amount: 32000,
          category: 'Makan',
          note: 'Makan siang',
          createdAt: today,
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(settings),
          expenseRepositoryProvider.overrideWithValue(expenses),
          nowProvider.overrideWithValue(() => DateTime(2026, 11, 25, 12)),
        ],
        child: MaterialApp(theme: AppTheme.light, home: const AddExpenseView()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Catat pengeluaran'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );

    await tester.enterText(find.byType(TextField).first, '18000');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('Rp24.073'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );

    await tester.tap(find.text('Makan'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNotNull,
    );
  });
}
