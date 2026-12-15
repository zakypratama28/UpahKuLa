import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upahku/core/date/calendar.dart';
import 'package:upahku/core/session/session_manager.dart';
import 'package:upahku/data/db/app_database.dart';
import 'package:upahku/data/repositories/bill_repository.dart';
import 'package:upahku/data/repositories/expense_repository.dart';
import 'package:upahku/data/repositories/local_auth_repository.dart';
import 'package:upahku/data/repositories/local_data_repository.dart';
import 'package:upahku/data/repositories/settings_repository.dart';
import 'package:upahku/domain/models/bill.dart';
import 'package:upahku/domain/models/expense.dart';
import 'package:upahku/domain/models/fixed_cost.dart';
import 'package:upahku/domain/models/pay_profile.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences preferences;
  late AppDatabase database;
  late LocalAuthRepository auth;
  late LocalSettingsRepository settings;
  late DriftExpenseRepository expenses;
  late DriftBillRepository bills;
  late DriftLocalDataRepository localData;
  final session = SessionManager.instance;

  setUp(() async {
    session.signOut();
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    database = AppDatabase.forTesting(NativeDatabase.memory());
    auth = LocalAuthRepository(database: database, preferences: preferences);
    settings = LocalSettingsRepository(preferences, database, session);
    expenses = DriftExpenseRepository(database, session);
    bills = DriftBillRepository(database, session);
    localData = DriftLocalDataRepository(
      database: database,
      settings: settings,
      session: session,
    );
  });

  tearDown(() async {
    session.signOut();
    await database.close();
  });

  test('data akun baru kosong dan akun lama tetap terpisah', () async {
    final userA = await auth.register(
      name: 'Akun A',
      email: 'a@email.com',
      password: 'rahasia123',
    );
    session.signIn(userA);
    await settings.savePayProfile(
      const PayProfile(salary: 8000000, payday: 25, savingsPercent: 10),
    );
    await settings.saveFixedCosts(const [
      FixedCost(name: 'Kos', type: FixedCostTypes.kos, amount: 1800000),
    ]);
    await expenses.addExpense(
      Expense(
        date: DateTime(2026, 12, 15),
        amount: 18000,
        category: 'Makan',
        note: 'Makan siang',
        createdAt: DateTime(2026, 12, 15, 12),
      ),
    );
    await bills.add(
      Bill(
        name: 'Internet',
        amount: 100000,
        dueDate: DateTime(2026, 12, 17),
        monthlyRecurring: true,
        paid: false,
      ),
    );

    final userB = await auth.register(
      name: 'Akun B',
      email: 'b@email.com',
      password: 'rahasia123',
    );
    session.signIn(userB);

    expect(settings.payProfile, isNull);
    expect(settings.setupComplete, isFalse);
    expect(await settings.watchFixedCosts().first, isEmpty);
    expect(await expenses.watchAllExpenses().first, isEmpty);
    expect(await bills.watchAll().first, isEmpty);

    await settings.savePayProfile(
      const PayProfile(salary: 5000000, payday: 10, savingsPercent: 5),
    );
    await expenses.addExpense(
      Expense(
        date: DateTime(2026, 12, 16),
        amount: 20000,
        category: 'Transport',
        note: 'Ojek',
        createdAt: DateTime(2026, 12, 16, 8),
      ),
    );

    session.signIn(userA);
    expect(settings.payProfile?.salary, 8000000);
    expect((await settings.watchFixedCosts().first).single.name, 'Kos');
    expect((await expenses.watchAllExpenses().first).single.amount, 18000);
    expect((await bills.watchAll().first).single.name, 'Internet');

    session.signIn(userB);
    expect(settings.payProfile?.salary, 5000000);
    expect((await expenses.watchAllExpenses().first).single.amount, 20000);
    expect(await bills.watchAll().first, isEmpty);
  });

  test('hapus data hanya mengosongkan akun yang sedang aktif', () async {
    final userA = await auth.register(
      name: 'Akun A',
      email: 'a@email.com',
      password: 'rahasia123',
    );
    final userB = await auth.register(
      name: 'Akun B',
      email: 'b@email.com',
      password: 'rahasia123',
    );

    session.signIn(userA);
    await settings.savePayProfile(
      const PayProfile(salary: 8000000, payday: 25, savingsPercent: 10),
    );
    await expenses.addExpense(
      Expense(
        date: DateTime(2026, 12, 15),
        amount: 18000,
        category: 'Makan',
        createdAt: DateTime(2026, 12, 15, 12),
      ),
    );

    session.signIn(userB);
    await settings.savePayProfile(
      const PayProfile(salary: 5000000, payday: 10, savingsPercent: 5),
    );
    await expenses.addExpense(
      Expense(
        date: DateTime(2026, 12, 16),
        amount: 20000,
        category: 'Transport',
        createdAt: DateTime(2026, 12, 16, 8),
      ),
    );

    session.signIn(userA);
    await localData.clearFinancialData();

    expect(settings.payProfile, isNull);
    expect(await expenses.watchAllExpenses().first, isEmpty);

    session.signIn(userB);
    expect(settings.payProfile?.salary, 5000000);
    expect((await expenses.watchAllExpenses().first).single.amount, 20000);
  });

  test('migrasi data lama masuk ke akun pertama saja', () async {
    final userA = await auth.register(
      name: 'Akun A',
      email: 'a@email.com',
      password: 'rahasia123',
    );
    final userB = await auth.register(
      name: 'Akun B',
      email: 'b@email.com',
      password: 'rahasia123',
    );

    await database.insertExpense(
      ExpensesCompanion.insert(
        tanggal: toDateKey(DateTime(2026, 11, 25)),
        nominal: 50000,
        kategori: 'Makan',
        dibuatPada: DateTime(2026, 11, 25, 12),
      ),
    );
    await preferences.setInt('gaji_bulanan', 7000000);
    await preferences.setInt('tanggal_gajian', 25);
    await preferences.setInt('persen_tabungan', 10);
    await preferences.setInt('pola_gajian', 0);
    await preferences.setInt('tanggal_gajian_kedua', 15);

    final ownerId = await database.oldestUserId();
    expect(ownerId, userA.id);
    await database.assignUnassignedDataToUser(ownerId!);
    await LocalSettingsRepository.migrateLegacyProfile(preferences, ownerId);

    session.signIn(userA);
    expect(settings.payProfile?.salary, 7000000);
    expect((await expenses.watchAllExpenses().first).single.amount, 50000);
    expect(preferences.containsKey('gaji_bulanan'), isFalse);

    session.signIn(userB);
    expect(settings.payProfile, isNull);
    expect(await expenses.watchAllExpenses().first, isEmpty);
  });
}
