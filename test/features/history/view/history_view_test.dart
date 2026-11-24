import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/app/theme/app_theme.dart';
import 'package:upahku/data/providers.dart';
import 'package:upahku/domain/models/expense.dart';
import 'package:upahku/features/history/view/history_view.dart';

import '../../../support/fake_repositories.dart';

void main() {
  testWidgets('riwayat menyaring minggu, hari ini, dan bulan', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final today = DateTime(2026, 11, 25, 12);
    final repository = FakeExpenseRepository(
      initialExpenses: [
        Expense(
          id: 1,
          date: DateTime(2026, 11, 21),
          amount: 15000,
          category: 'Makan',
          createdAt: DateTime(2026, 11, 21, 12),
        ),
        Expense(
          id: 2,
          date: DateTime(2026, 11, 23),
          amount: 20000,
          category: 'Transport',
          createdAt: DateTime(2026, 11, 23, 8),
        ),
        Expense(
          id: 3,
          date: DateTime(2026, 11, 25),
          amount: 30000,
          category: 'Makan',
          createdAt: today,
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          expenseRepositoryProvider.overrideWithValue(repository),
          nowProvider.overrideWithValue(() => today),
        ],
        child: MaterialApp(theme: AppTheme.light, home: const HistoryView()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Rp50.000'), findsOneWidget);
    expect(find.text('2 catatan'), findsOneWidget);

    await tester.tap(find.text('Hari ini'));
    await tester.pumpAndSettle();
    expect(find.text('Rp30.000'), findsNWidgets(2));
    expect(find.text('1 catatan'), findsOneWidget);

    await tester.tap(find.text('Bulan ini'));
    await tester.pumpAndSettle();
    expect(find.text('Rp65.000'), findsOneWidget);
    expect(find.text('3 catatan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
