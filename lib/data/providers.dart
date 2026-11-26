import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/date/calendar.dart';
import '../domain/calculators/pay_cycle.dart';
import '../domain/models/bill.dart';
import '../domain/models/expense.dart';
import '../domain/models/fixed_cost.dart';
import '../domain/models/pay_profile.dart';
import 'db/app_database.dart';
import 'notifications/notification_service.dart';
import 'repositories/auth_repository.dart';
import 'repositories/bill_repository.dart';
import 'repositories/expense_repository.dart';
import 'repositories/local_auth_repository.dart';
import 'repositories/local_data_repository.dart';
import 'repositories/settings_repository.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw StateError('SharedPreferences belum diinisialisasi'),
);

final nowProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(),
);

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return LocalSettingsRepository(
    ref.watch(sharedPreferencesProvider),
    ref.watch(appDatabaseProvider),
  );
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return LocalAuthRepository(
    database: ref.watch(appDatabaseProvider),
    preferences: ref.watch(sharedPreferencesProvider),
  );
});

final localDataRepositoryProvider = Provider<LocalDataRepository>((ref) {
  return DriftLocalDataRepository(
    database: ref.watch(appDatabaseProvider),
    settings: ref.watch(settingsRepositoryProvider),
  );
});

final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  return DriftExpenseRepository(ref.watch(appDatabaseProvider));
});

final billRepositoryProvider = Provider<BillRepository>((ref) {
  return DriftBillRepository(ref.watch(appDatabaseProvider));
});

final allExpensesProvider = StreamProvider<List<Expense>>((ref) {
  return ref.watch(expenseRepositoryProvider).watchAllExpenses();
});

final billsProvider = StreamProvider<List<Bill>>((ref) {
  return ref.watch(billRepositoryProvider).watchAll();
});

final payProfileProvider = Provider<PayProfile?>((ref) {
  return ref.watch(settingsRepositoryProvider).payProfile;
});

final expenseByIdProvider = FutureProvider.family<Expense?, int>((
  ref,
  id,
) async {
  return ref.watch(expenseRepositoryProvider).getExpense(id);
});

final currentCycleProvider = Provider<PayCycle?>((ref) {
  final profile = ref.watch(payProfileProvider);
  if (profile == null) return null;
  return PayCycle.forPattern(
    pattern: profile.pattern,
    today: ref.watch(nowProvider)(),
    payday: profile.payday,
    secondPayday: profile.secondPayday,
  );
});

final fixedCostsProvider = StreamProvider<List<FixedCost>>((ref) {
  return ref.watch(settingsRepositoryProvider).watchFixedCosts();
});

final cycleExpensesProvider = StreamProvider<List<Expense>>((ref) {
  final cycle = ref.watch(currentCycleProvider);
  if (cycle == null) return Stream<List<Expense>>.value(const []);
  final today = dateOnly(ref.watch(nowProvider)());
  return ref
      .watch(expenseRepositoryProvider)
      .watchExpensesBetween(cycle.start, addDays(today, 1));
});
