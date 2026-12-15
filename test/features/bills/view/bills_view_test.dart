import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/app/theme/app_theme.dart';
import 'package:upahku/domain/models/bill.dart';
import 'package:upahku/features/bills/view/bills_view.dart';

import '../../../support/fake_repositories.dart';
import '../../../support/test_harness.dart';

void main() {
  testWidgets('tagihan menampilkan bulan dan tab belum lunas/lunas', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final now = DateTime(2026, 11, 25);
    final repository = FakeBillRepository(
      initialBills: [
        Bill(
          id: 1,
          name: 'Paket internet',
          amount: 100000,
          dueDate: DateTime(2026, 11, 19),
          monthlyRecurring: true,
          paid: false,
        ),
        Bill(
          id: 2,
          name: 'Kos',
          amount: 1800000,
          dueDate: DateTime(2026, 11, 25),
          monthlyRecurring: true,
          paid: true,
          paidDate: DateTime(2026, 11, 24),
        ),
      ],
    );

    final harness = await TestHarness.create(now: now, bills: repository);
    await tester.pumpWidget(
      testScreen(harness, const BillsView(), theme: AppTheme.light),
    );
    await tester.pumpAndSettle();

    expect(find.text('1 tagihan'), findsOneWidget);
    expect(find.text('1 terlewat'), findsOneWidget);
    expect(find.text('Paket internet'), findsOneWidget);

    await tester.tap(find.text('Lunas'));
    await tester.pumpAndSettle();
    expect(find.text('Kos'), findsOneWidget);
    expect(find.text('1 lunas'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tandai lunas meminta konfirmasi sebelum mencatat pengeluaran', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // Arrange: satu tagihan belum lunas bulan Desember 2026.
    final now = DateTime(2026, 12, 15, 12);
    final bills = FakeBillRepository(
      initialBills: [
        Bill(
          id: 1,
          name: 'airlis',
          amount: 400000,
          dueDate: DateTime(2026, 12, 17),
          monthlyRecurring: true,
          paid: false,
        ),
      ],
    );
    final expenses = FakeExpenseRepository();
    final harness = await TestHarness.create(
      now: now,
      bills: bills,
      expenses: expenses,
    );
    await tester.pumpWidget(
      testScreen(harness, const BillsView(), theme: AppTheme.light),
    );
    await tester.pumpAndSettle();

    // Act: tap Tandai lunas, lalu batalkan lewat dialog.
    await tester.tap(find.text('Tandai lunas'));
    await tester.pumpAndSettle();
    expect(find.text('Tandai tagihan lunas?'), findsOneWidget);
    expect(find.textContaining('airlis · Rp400.000'), findsOneWidget);

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();

    // Assert: dibatalkan, tagihan belum lunas dan belum ada pengeluaran.
    expect(find.text('Tandai tagihan lunas?'), findsNothing);
    expect(bills.bills.single.paid, isFalse);
    expect(expenses.expenses, isEmpty);

    // Act: tap Tandai lunas lalu konfirmasi.
    await tester.tap(find.text('Tandai lunas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ya, tandai lunas'));
    await tester.pumpAndSettle();

    // Assert: tagihan lunas dan pengeluaran otomatis tercatat.
    expect(bills.bills.single.paid, isTrue);
    expect(expenses.expenses, hasLength(1));
    expect(expenses.expenses.single.amount, 400000);
    expect(expenses.expenses.single.note, 'airlis');
    expect(expenses.expenses.single.date, DateTime(2026, 12, 15));

    await tester.tap(find.text('Lunas'));
    await tester.pumpAndSettle();
    expect(find.text('airlis'), findsOneWidget);
    expect(find.text('1 lunas'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tagihan bulan depan dan bulan lalu tetap tampil di daftar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // Arrange: bulan ini November 2026, dengan tagihan Desember dan Oktober.
    final now = DateTime(2026, 11, 25, 12);
    final bills = FakeBillRepository(
      initialBills: [
        Bill(
          id: 1,
          name: 'Internet',
          amount: 100000,
          dueDate: DateTime(2026, 12, 17),
          monthlyRecurring: true,
          paid: false,
        ),
        Bill(
          id: 2,
          name: 'Listrik',
          amount: 185000,
          dueDate: DateTime(2026, 10, 20),
          monthlyRecurring: true,
          paid: false,
        ),
      ],
    );
    final harness = await TestHarness.create(now: now, bills: bills);

    // Act
    await tester.pumpWidget(
      testScreen(harness, const BillsView(), theme: AppTheme.light),
    );
    await tester.pumpAndSettle();

    // Assert: kedua tagihan lintas bulan tampil dan ikut dihitung.
    expect(find.text('2 tagihan'), findsOneWidget);
    expect(find.text('Internet'), findsOneWidget);
    expect(find.text('Listrik'), findsOneWidget);
    expect(find.text('Rp285.000'), findsOneWidget);
    expect(find.text('1 terlewat'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
