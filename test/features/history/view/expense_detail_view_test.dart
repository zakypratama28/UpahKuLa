import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/app/theme/app_colors.dart';
import 'package:upahku/app/theme/app_theme.dart';
import 'package:upahku/domain/models/expense.dart';
import 'package:upahku/features/history/view/expense_detail_view.dart';

import '../../../support/fake_repositories.dart';
import '../../../support/test_harness.dart';

void main() {
  testWidgets('detail catatan tampil di dalam Scaffold dengan latar terang', (
    tester,
  ) async {
    // Arrange
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final today = DateTime(2026, 12, 15, 12);
    final expenses = FakeExpenseRepository(
      initialExpenses: [
        Expense(
          id: 1,
          date: DateTime(2026, 12, 15),
          amount: 50000,
          category: 'Transport',
          note: 'pertamax',
          createdAt: DateTime(2026, 12, 15, 18, 13),
        ),
      ],
    );
    final harness = await TestHarness.create(now: today, expenses: expenses);

    // Act
    await tester.pumpWidget(
      testScreen(
        harness,
        const ExpenseDetailView(id: 1),
        theme: AppTheme.light,
      ),
    );
    await tester.pumpAndSettle();

    // Assert: Scaffold + SafeArea membungkus konten sehingga tema tidak jatuh
    // ke gaya fallback (latar hitam dan teks bergaris bawah kuning).
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, AppColors.background);
    expect(find.byType(SafeArea), findsWidgets);
    expect(find.text('Detail catatan'), findsOneWidget);
    expect(find.text('pertamax'), findsNWidgets(2));
    expect(find.text('Rp50.000'), findsOneWidget);
    expect(find.text('Transport'), findsOneWidget);
    expect(find.text('18.13'), findsOneWidget);
    expect(find.text('Ubah catatan'), findsOneWidget);

    // Tombol hapus aktif dan membuka lembar konfirmasi.
    await tester.ensureVisible(find.text('Hapus catatan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus catatan'));
    await tester.pumpAndSettle();
    expect(find.text('Hapus catatan ini?'), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.text('Hapus catatan ini?'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
