import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Users, Expenses, FixedCosts, Bills])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'upahku'));

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 4;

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
      if (from < 4) {
        await migrator.addColumn(expenses, expenses.userId);
        await migrator.addColumn(fixedCosts, fixedCosts.userId);
        await migrator.addColumn(bills, bills.userId);
      }
    },
  );

  Stream<List<ExpenseRow>> watchAllExpensesForUser(int userId) {
    final query = select(expenses)
      ..where((row) => row.userId.equals(userId))
      ..orderBy([
        (row) => OrderingTerm.desc(row.tanggal),
        (row) => OrderingTerm.desc(row.dibuatPada),
      ]);
    return query.watch();
  }

  Future<ExpenseRow?> getExpenseById(int id, int userId) {
    return (select(expenses)
          ..where((row) => row.id.equals(id) & row.userId.equals(userId)))
        .getSingleOrNull();
  }

  Future<void> updateExpense(int id, int userId, ExpensesCompanion expense) {
    return (update(expenses)
          ..where((row) => row.id.equals(id) & row.userId.equals(userId)))
        .write(expense);
  }

  Stream<List<ExpenseRow>> watchExpensesBetweenKeys(
    int userId,
    int startKey,
    int endKeyExclusive,
  ) {
    final query = select(expenses)
      ..where(
        (row) =>
            row.userId.equals(userId) &
            row.tanggal.isBiggerOrEqualValue(startKey) &
            row.tanggal.isSmallerThanValue(endKeyExclusive),
      )
      ..orderBy([(row) => OrderingTerm.desc(row.dibuatPada)]);
    return query.watch();
  }

  Future<int> insertExpense(ExpensesCompanion expense) {
    return into(expenses).insert(expense);
  }

  Future<void> deleteExpenseById(int id, int userId) {
    return (delete(
      expenses,
    )..where((row) => row.id.equals(id) & row.userId.equals(userId))).go();
  }

  Stream<List<BillRow>> watchAllBillsForUser(int userId) {
    final query = select(bills)
      ..where((row) => row.userId.equals(userId))
      ..orderBy([
        (row) => OrderingTerm.asc(row.lunas),
        (row) => OrderingTerm.asc(row.jatuhTempo),
      ]);
    return query.watch();
  }

  Future<int> insertBill(BillsCompanion bill) {
    return into(bills).insert(bill);
  }

  Future<void> updateBill(int id, int userId, BillsCompanion bill) {
    return (update(bills)
          ..where((row) => row.id.equals(id) & row.userId.equals(userId)))
        .write(bill);
  }

  Future<void> markBillPaid(int id, int userId, int paidDateKey) {
    return (update(
      bills,
    )..where((row) => row.id.equals(id) & row.userId.equals(userId))).write(
      BillsCompanion(
        lunas: const Value(true),
        tanggalLunas: Value(paidDateKey),
      ),
    );
  }

  Future<void> deleteBillById(int id, int userId) {
    return (delete(
      bills,
    )..where((row) => row.id.equals(id) & row.userId.equals(userId))).go();
  }

  Stream<List<FixedCostRow>> watchFixedCostsForUser(int userId) {
    final query = select(fixedCosts)
      ..where((row) => row.userId.equals(userId))
      ..orderBy([(row) => OrderingTerm.asc(row.id)]);
    return query.watch();
  }

  Future<void> replaceFixedCostsForUser(
    int userId,
    List<FixedCostsCompanion> rows,
  ) {
    return transaction(() async {
      await (delete(
        fixedCosts,
      )..where((row) => row.userId.equals(userId))).go();
      for (final row in rows) {
        await into(fixedCosts).insert(row.copyWith(userId: Value(userId)));
      }
    });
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

  Future<int?> oldestUserId() async {
    final rows =
        await (select(users)
              ..orderBy([(row) => OrderingTerm.asc(row.id)])
              ..limit(1))
            .get();
    return rows.isEmpty ? null : rows.first.id;
  }

  Future<void> assignUnassignedDataToUser(int userId) {
    return transaction(() async {
      await (update(expenses)..where((row) => row.userId.equals(0))).write(
        ExpensesCompanion(userId: Value(userId)),
      );
      await (update(bills)..where((row) => row.userId.equals(0))).write(
        BillsCompanion(userId: Value(userId)),
      );
      await (update(fixedCosts)..where((row) => row.userId.equals(0))).write(
        FixedCostsCompanion(userId: Value(userId)),
      );
    });
  }

  Future<void> clearFinancialDataForUser(int userId) {
    return transaction(() async {
      await (delete(expenses)..where((row) => row.userId.equals(userId))).go();
      await (delete(bills)..where((row) => row.userId.equals(userId))).go();
      await (delete(
        fixedCosts,
      )..where((row) => row.userId.equals(userId))).go();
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
}
