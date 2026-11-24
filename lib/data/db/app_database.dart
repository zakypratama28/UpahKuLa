import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Users, Expenses, FixedCosts, Bills])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'upahku'));

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.createTable(users);
      }
      if (from < 3) {
        await migrator.addColumn(bills, bills.pengingatHari);
      }
    },
  );

  Stream<List<ExpenseRow>> watchAllExpenses() {
    final query = select(expenses)
      ..orderBy([
        (row) => OrderingTerm.desc(row.tanggal),
        (row) => OrderingTerm.desc(row.dibuatPada),
      ]);
    return query.watch();
  }

  Future<ExpenseRow?> getExpenseById(int id) {
    return (select(
      expenses,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
  }

  Future<void> updateExpense(int id, ExpensesCompanion expense) {
    return (update(expenses)..where((row) => row.id.equals(id))).write(expense);
  }

  Stream<List<ExpenseRow>> watchExpensesForDateKey(int key) {
    final query = select(expenses)
      ..where((row) => row.tanggal.equals(key))
      ..orderBy([(row) => OrderingTerm.desc(row.dibuatPada)]);
    return query.watch();
  }

  Stream<List<ExpenseRow>> watchExpensesBetweenKeys(
    int startKey,
    int endKeyExclusive,
  ) {
    final query = select(expenses)
      ..where(
        (row) =>
            row.tanggal.isBiggerOrEqualValue(startKey) &
            row.tanggal.isSmallerThanValue(endKeyExclusive),
      )
      ..orderBy([(row) => OrderingTerm.desc(row.dibuatPada)]);
    return query.watch();
  }

  Future<int> insertExpense(ExpensesCompanion expense) {
    return into(expenses).insert(expense);
  }

  Future<void> deleteExpenseById(int id) {
    return (delete(expenses)..where((row) => row.id.equals(id))).go();
  }

  Stream<List<BillRow>> watchAllBills() {
    final query = select(bills)
      ..orderBy([
        (row) => OrderingTerm.asc(row.lunas),
        (row) => OrderingTerm.asc(row.jatuhTempo),
      ]);
    return query.watch();
  }

  Future<int> insertBill(BillsCompanion bill) {
    return into(bills).insert(bill);
  }

  Future<void> updateBill(int id, BillsCompanion bill) {
    return (update(bills)..where((row) => row.id.equals(id))).write(bill);
  }

  Future<void> markBillPaid(int id, int paidDateKey) {
    return (update(bills)..where((row) => row.id.equals(id))).write(
      BillsCompanion(
        lunas: const Value(true),
        tanggalLunas: Value(paidDateKey),
      ),
    );
  }

  Future<void> deleteBillById(int id) {
    return (delete(bills)..where((row) => row.id.equals(id))).go();
  }

  Stream<List<FixedCostRow>> watchFixedCosts() {
    final query = select(fixedCosts)
      ..orderBy([(row) => OrderingTerm.asc(row.id)]);
    return query.watch();
  }

  Future<UserRow?> findUserByEmail(String email) {
    return (select(
      users,
    )..where((row) => row.email.equals(email))).getSingleOrNull();
  }

  Future<UserRow?> findUserById(int id) {
    return (select(users)..where((row) => row.id.equals(id))).getSingleOrNull();
  }

  Future<int> insertUser(UsersCompanion user) {
    return into(users).insert(user);
  }

  Future<void> updateUserPassword(int id, String passwordHash, String salt) {
    return (update(users)..where((row) => row.id.equals(id))).write(
      UsersCompanion(passwordHash: Value(passwordHash), salt: Value(salt)),
    );
  }

  Future<void> clearFinancialData() {
    return transaction(() async {
      await delete(expenses).go();
      await delete(bills).go();
      await delete(fixedCosts).go();
    });
  }

  Future<void> deleteAllData() {
    return transaction(() async {
      await delete(expenses).go();
      await delete(bills).go();
      await delete(fixedCosts).go();
      await delete(users).go();
    });
  }

  Future<void> replaceFixedCosts(List<FixedCostsCompanion> rows) {
    return transaction(() async {
      await delete(fixedCosts).go();
      for (final row in rows) {
        await into(fixedCosts).insert(row);
      }
    });
  }
}
