import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/app/theme/app_theme.dart';
import 'package:upahku/core/widgets/category_chip.dart';
import 'package:upahku/domain/models/expense.dart';
import 'package:upahku/domain/models/fixed_cost.dart';
import 'package:upahku/domain/models/pay_profile.dart';
import 'package:upahku/features/expense/view/add_expense_view.dart';

import '../../../support/fake_repositories.dart';
import '../../../support/test_harness.dart';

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

    final harness = await TestHarness.create(
      now: DateTime(2026, 11, 25, 12),
      settings: settings,
      expenses: expenses,
    );
    await tester.pumpWidget(
      testScreen(harness, const AddExpenseView(), theme: AppTheme.light),
    );
    await tester.pumpAndSettle();

    expect(find.text('Catat pengeluaran'), findsOneWidget);
    expect(find.text('1. Nominal'), findsNothing);
    expect(find.text('2. Kategori'), findsNothing);
    expect(find.text('3. Simpan'), findsNothing);
    expect(find.text('Nominal'), findsOneWidget);
    expect(find.text('Kategori'), findsOneWidget);
    expect(find.text('Masukkan nominal'), findsOneWidget);
    expect(find.text('0'), findsNothing);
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
    expect(find.text('Simpan'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNotNull,
    );
  });

  testWidgets('chip kategori tersusun rapat dan tidak selebar layar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // Arrange
    final harness = await TestHarness.create(now: DateTime(2026, 11, 25, 12));
    await tester.pumpWidget(
      testScreen(harness, const AddExpenseView(), theme: AppTheme.light),
    );
    await tester.pumpAndSettle();

    // Act: tidak ada aksi, hanya membaca ukuran chip hasil layout.

    // Assert: dua chip pertama muat dalam satu baris dan tidak melebar penuh.
    final makan = find.widgetWithText(CategoryChip, 'Makan');
    final transport = find.widgetWithText(CategoryChip, 'Transport');
    expect(makan, findsOneWidget);
    expect(transport, findsOneWidget);
    expect(tester.getSize(makan).width, lessThan(200));
    expect(tester.getTopLeft(makan).dy, tester.getTopLeft(transport).dy);
    expect(tester.takeException(), isNull);
  });
}
