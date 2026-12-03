import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:upahku/app/app.dart';
import 'package:upahku/app/router.dart';
import 'package:upahku/data/notifications/notification_service.dart';
import 'package:upahku/data/repositories/auth_repository.dart';
import 'package:upahku/data/repositories/bill_repository.dart';
import 'package:upahku/data/repositories/expense_repository.dart';
import 'package:upahku/data/repositories/local_data_repository.dart';
import 'package:upahku/data/repositories/notification_repository.dart';
import 'package:upahku/data/repositories/parameter_repository.dart';
import 'package:upahku/data/repositories/settings_repository.dart';
import 'package:upahku/domain/models/bill.dart';
import 'package:upahku/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:upahku/features/bills/viewmodel/bill_viewmodel.dart';
import 'package:upahku/features/calculator/viewmodel/loan_form_viewmodel.dart';
import 'package:upahku/features/expense/viewmodel/add_expense_viewmodel.dart';
import 'package:upahku/features/expense/viewmodel/expense_viewmodel.dart';
import 'package:upahku/features/home/viewmodel/home_viewmodel.dart';
import 'package:upahku/features/notifications/viewmodel/notification_viewmodel.dart';
import 'package:upahku/features/profile/viewmodel/profile_viewmodel.dart';
import 'package:upahku/features/settings/viewmodel/settings_viewmodel.dart';
import 'package:upahku/features/setup/viewmodel/setup_viewmodel.dart';

import 'fake_repositories.dart';

class FakeLocalDataRepository implements LocalDataRepository {
  @override
  Future<void> clearFinancialData() async {}

  @override
  Future<void> resetDevice() async {}
}

class FakeNotificationService extends NotificationService {
  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> sync({
    required SettingsRepository settings,
    required List<Bill> bills,
    required int dailyLimit,
  }) async {}
}

/// Kumpulan fake repository + ViewModel untuk widget test.
class TestHarness {
  TestHarness._({
    required this.now,
    required this.settings,
    required this.authRepository,
    required this.expenseRepository,
    required this.billRepository,
    required this.localData,
    required this.notificationRepository,
    required this.parameterRepository,
  }) {
    auth = AuthViewModel(authRepository);
    profile = ProfileViewModel(settings, localData, _now);
    setup = SetupViewModel(settings, _now);
    settingsViewModel = SettingsViewModel(
      settings,
      localData,
      notificationService,
      billRepository,
      parameterRepository,
    );
    notification = NotificationViewModel(notificationRepository, _now);
    bills = BillViewModel(
      billRepository,
      expenseRepository,
      settingsViewModel,
      _now,
    );
    loan = LoanCalcViewModel();
    expenses = ExpenseViewModel(expenseRepository, _now);
    addExpense = AddExpenseViewModel(expenseRepository, _now);
    home = HomeViewModel(profile, expenseRepository, _now);
    router = createRouter(auth: auth, profile: profile);
  }

  static Future<TestHarness> create({
    DateTime? now,
    FakeSettingsRepository? settings,
    FakeAuthRepository? auth,
    FakeExpenseRepository? expenses,
    FakeBillRepository? bills,
    InMemoryNotificationRepository? notifications,
    InMemoryParameterRepository? parameters,
  }) async {
    final harness = TestHarness._(
      now: now ?? DateTime(2026, 11, 25, 12),
      settings: settings ?? FakeSettingsRepository(),
      authRepository: auth ?? FakeAuthRepository(),
      expenseRepository: expenses ?? FakeExpenseRepository(),
      billRepository: bills ?? FakeBillRepository(),
      localData: FakeLocalDataRepository(),
      notificationRepository:
          notifications ??
          InMemoryNotificationRepository(
            now: now ?? DateTime(2026, 11, 25, 12),
          ),
      parameterRepository: parameters ?? InMemoryParameterRepository(),
    );
    await harness.profile.reload();
    await harness.auth.loadCurrentUser();
    await harness.notification.load();
    return harness;
  }

  final DateTime now;
  final FakeSettingsRepository settings;
  final FakeAuthRepository authRepository;
  final FakeExpenseRepository expenseRepository;
  final FakeBillRepository billRepository;
  final FakeLocalDataRepository localData;
  final InMemoryNotificationRepository notificationRepository;
  final InMemoryParameterRepository parameterRepository;
  final FakeNotificationService notificationService = FakeNotificationService();

  late final AuthViewModel auth;
  late final ProfileViewModel profile;
  late final SetupViewModel setup;
  late final SettingsViewModel settingsViewModel;
  late final NotificationViewModel notification;
  late final BillViewModel bills;
  late final LoanCalcViewModel loan;
  late final ExpenseViewModel expenses;
  late final AddExpenseViewModel addExpense;
  late final HomeViewModel home;
  late final GoRouter router;

  DateTime _now() => now;

  List<SingleChildWidget> get providers => [
    Provider<DateTime Function()>.value(value: _now),
    Provider<SettingsRepository>.value(value: settings),
    Provider<AuthRepository>.value(value: authRepository),
    Provider<ExpenseRepository>.value(value: expenseRepository),
    Provider<BillRepository>.value(value: billRepository),
    Provider<LocalDataRepository>.value(value: localData),
    Provider<NotificationRepository>.value(value: notificationRepository),
    Provider<ParameterRepository>.value(value: parameterRepository),
    Provider<NotificationService>.value(value: notificationService),
    ChangeNotifierProvider<AuthViewModel>.value(value: auth),
    ChangeNotifierProvider<ProfileViewModel>.value(value: profile),
    ChangeNotifierProvider<SetupViewModel>.value(value: setup),
    ChangeNotifierProvider<SettingsViewModel>.value(value: settingsViewModel),
    ChangeNotifierProvider<NotificationViewModel>.value(value: notification),
    ChangeNotifierProvider<BillViewModel>.value(value: bills),
    ChangeNotifierProvider<LoanCalcViewModel>.value(value: loan),
    ChangeNotifierProvider<ExpenseViewModel>.value(value: expenses),
    ChangeNotifierProvider<AddExpenseViewModel>.value(value: addExpense),
    ChangeNotifierProvider<HomeViewModel>.value(value: home),
  ];

  Widget wrap(Widget child) {
    return MultiProvider(providers: providers, child: child);
  }

  Widget app() {
    return MultiProvider(
      providers: providers,
      child: UpahKuApp(router: router),
    );
  }
}

/// MaterialApp sederhana untuk memompa satu layar di dalam provider.
Widget testScreen(TestHarness harness, Widget screen, {ThemeData? theme}) {
  return harness.wrap(MaterialApp(theme: theme, home: screen));
}
