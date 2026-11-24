import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/app/theme/app_theme.dart';
import 'package:upahku/data/providers.dart';
import 'package:upahku/domain/models/bill.dart';
import 'package:upahku/domain/models/expense.dart';
import 'package:upahku/domain/models/fixed_cost.dart';
import 'package:upahku/domain/models/pay_profile.dart';
import 'package:upahku/domain/models/user.dart';
import 'package:upahku/features/bills/view/bills_view.dart';
import 'package:upahku/features/calculator/view/calculator_view.dart';
import 'package:upahku/features/history/view/edit_expense_view.dart';
import 'package:upahku/features/history/view/history_view.dart';
import 'package:upahku/features/home/view/home_view.dart';
import 'package:upahku/features/legality/view/legality_view.dart';
import 'package:upahku/features/notifications/view/notifications_view.dart';
import 'package:upahku/features/profile/view/profile_view.dart';
import 'package:upahku/features/warning/view/warning_view.dart';
import 'package:upahku/features/auth/view/forgot_password_view.dart';
import 'package:upahku/features/auth/view/login_view.dart';
import 'package:upahku/features/auth/view/register_view.dart';
import 'package:upahku/features/onboarding/view/onboarding_view.dart';

import '../support/fake_repositories.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final now = DateTime(2026, 11, 25, 12);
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
      FixedCost(name: 'Cicilan', type: FixedCostTypes.cicilan, amount: 300000),
    ],
  );
  final expenses = FakeExpenseRepository(
    initialExpenses: [
      Expense(
        id: 1,
        date: now,
        amount: 32000,
        category: 'Makan',
        note: 'Makan siang',
        createdAt: now,
      ),
      Expense(
        id: 2,
        date: now.subtract(const Duration(days: 1)),
        amount: 68500,
        category: 'Pulsa dan data',
        note: 'Paket data',
        createdAt: now,
      ),
    ],
  );
  final bills = FakeBillRepository(
    initialBills: [
      Bill(
        id: 1,
        name: 'Listrik token',
        amount: 185000,
        dueDate: now.add(const Duration(days: 1)),
        monthlyRecurring: true,
        paid: false,
      ),
      Bill(
        id: 2,
        name: 'Kos bulanan',
        amount: 1800000,
        dueDate: now.subtract(const Duration(days: 24)),
        monthlyRecurring: true,
        paid: true,
        paidDate: now.subtract(const Duration(days: 24)),
      ),
    ],
  );
  final auth = FakeAuthRepository(
    currentUserValue: const User(
      id: 1,
      name: 'Dimas',
      email: 'dimas@email.com',
    ),
  );

  Future<void> pumpScreen(
    WidgetTester tester,
    Widget screen, {
    List<Override> extra = const [],
  }) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(settings),
          expenseRepositoryProvider.overrideWithValue(expenses),
          billRepositoryProvider.overrideWithValue(bills),
          authRepositoryProvider.overrideWithValue(auth),
          nowProvider.overrideWithValue(() => now),
          ...extra,
        ],
        child: MaterialApp(theme: AppTheme.light, home: screen),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
  }

  testWidgets('beranda baru tidak overflow pada 360 dp', (tester) async {
    await pumpScreen(tester, const HomeView());
    expect(find.textContaining('Halo,'), findsOneWidget);
  });

  testWidgets('riwayat tidak overflow pada 360 dp', (tester) async {
    await pumpScreen(tester, const HistoryView());
    expect(find.text('Riwayat'), findsOneWidget);
  });

  testWidgets('ubah pengeluaran tidak overflow pada 360 dp', (tester) async {
    await pumpScreen(tester, const EditExpenseView(id: 1));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Ubah catatan'), findsOneWidget);
  });

  testWidgets('tagihan tidak overflow pada 360 dp', (tester) async {
    await pumpScreen(tester, const BillsView());
    expect(find.text('Tagihan'), findsOneWidget);
  });

  testWidgets('peringatan dini tidak overflow pada 360 dp', (tester) async {
    await pumpScreen(tester, const WarningView());
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Peringatan dini'), findsOneWidget);
  });

  testWidgets('notifikasi tidak overflow pada 360 dp', (tester) async {
    await pumpScreen(tester, const NotificationsView());
    expect(find.text('Notifikasi'), findsOneWidget);
  });

  testWidgets('akun tidak overflow pada 360 dp', (tester) async {
    await pumpScreen(tester, const ProfileView());
    expect(find.text('Akun'), findsOneWidget);
  });

  testWidgets('kalkulator tidak overflow pada 360 dp', (tester) async {
    await pumpScreen(tester, const CalculatorView());
    expect(find.text('Kalkulator Biaya Pinjaman'), findsOneWidget);
  });

  testWidgets('cek legalitas tidak overflow pada 360 dp', (tester) async {
    await pumpScreen(tester, const LegalityView());
    expect(find.text('Cek sebelum meminjam'), findsOneWidget);
  });

  testWidgets('lupa kata sandi tidak overflow pada 360 dp', (tester) async {
    await pumpScreen(tester, const ForgotPasswordView());
    expect(find.text('Satu-satunya cara: atur ulang akun'), findsOneWidget);
  });

  testWidgets('login tidak overflow pada 360 dp', (tester) async {
    await pumpScreen(tester, const LoginView());
    expect(find.text('Selamat datang kembali'), findsOneWidget);
  });

  testWidgets('daftar tidak overflow pada 360 dp', (tester) async {
    await pumpScreen(tester, const RegisterView());
    expect(find.text('Buat akun'), findsOneWidget);
  });

  testWidgets('onboarding tidak overflow pada 360 dp', (tester) async {
    await pumpScreen(tester, const OnboardingView());
    expect(find.text('Aman hari ini'), findsWidgets);
  });
}
