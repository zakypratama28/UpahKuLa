import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/domain/models/expense.dart';
import 'package:upahku/domain/models/pay_profile.dart';
import 'package:upahku/domain/models/user.dart';

import '../support/fake_repositories.dart';
import '../support/test_harness.dart';

void main() {
  Future<TestHarness> readyHarness({FakeExpenseRepository? expenses}) {
    return TestHarness.create(
      settings: FakeSettingsRepository(
        onboardingDone: true,
        notificationPermissionAsked: true,
        payProfile: const PayProfile(
          salary: 8500000,
          payday: 7,
          savingsPercent: 50,
        ),
      ),
      auth: FakeAuthRepository(
        currentUserValue: const User(
          id: 1,
          name: 'Dimas',
          email: 'dimas@email.com',
        ),
      ),
      expenses: expenses,
    );
  }

  testWidgets('riwayat membuka detail lalu layar ubah', (tester) async {
    final now = DateTime(2026, 11, 25);
    final harness = await readyHarness(
      expenses: FakeExpenseRepository(
        initialExpenses: [
          Expense(
            id: 1,
            date: now,
            amount: 18000,
            category: 'Makan',
            note: 'Makan siang',
            createdAt: now,
          ),
        ],
      ),
    );
    await tester.pumpWidget(harness.app());
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Riwayat').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Makan siang'));
    await tester.pumpAndSettle();

    expect(find.text('Detail catatan'), findsOneWidget);
    await tester.tap(find.text('Ubah catatan'));
    await tester.pumpAndSettle();

    expect(find.text('Simpan perubahan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('akun dapat membuka mode ubah data gaji', (tester) async {
    final harness = await readyHarness();
    await tester.pumpWidget(harness.app());
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Akun').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ubah data gaji'));
    await tester.pumpAndSettle();

    expect(find.text('Atur siklus gajian'), findsOneWidget);
    expect(find.text('Langkah 1 dari 2'), findsOneWidget);

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(find.text('Gaji bulanan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
