import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Users, Expenses, FixedCosts, Bills])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'upahku'));

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (migrator) => migrator.createAll(),
        onUpgrade: (migrator, from, to) async {
          if (from < 2) {
            await migrator.createTable(users);
          }
        },
      );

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

  Stream<List<FixedCostRow>> watchFixedCosts() {
    final query = select(fixedCosts)
      ..orderBy([(row) => OrderingTerm.asc(row.id)]);
    return query.watch();
  }

  Future<UserRow?> findUserByEmail(String email) {
    return (select(users)..where((row) => row.email.equals(email)))
        .getSingleOrNull();
  }

  Future<UserRow?> findUserById(int id) {
    return (select(users)..where((row) => row.id.equals(id)))
        .getSingleOrNull();
  }

  Future<int> insertUser(UsersCompanion user) {
    return into(users).insert(user);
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
