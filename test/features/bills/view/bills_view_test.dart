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

    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('1 terlewat'), findsOneWidget);
    expect(find.text('Paket internet'), findsOneWidget);

    await tester.tap(find.text('Lunas'));
    await tester.pumpAndSettle();
    expect(find.text('Kos'), findsOneWidget);
    expect(find.text('1 lunas'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
