import 'package:drift/drift.dart';

import '../../core/date/calendar.dart';
import '../../domain/models/expense.dart';
import '../db/app_database.dart';

abstract interface class ExpenseRepository {
  Stream<List<Expense>> watchExpensesBetween(
    DateTime startInclusive,
    DateTime endExclusive,
  );

  Future<void> addExpense(Expense expense);

  Future<void> deleteExpense(int id);
}

class DriftExpenseRepository implements ExpenseRepository {
  DriftExpenseRepository(this._database);

  final AppDatabase _database;

  @override
  Stream<List<Expense>> watchExpensesBetween(
    DateTime startInclusive,
    DateTime endExclusive,
  ) {
    return _database
        .watchExpensesBetweenKeys(
          toDateKey(startInclusive),
          toDateKey(endExclusive),
        )
        .map(
          (rows) => rows
              .map(
                (row) => Expense(
                  id: row.id,
                  date: fromDateKey(row.tanggal),
                  amount: row.nominal,
                  category: row.kategori,
                  note: row.catatan,
                  createdAt: row.dibuatPada,
                ),
              )
              .toList(growable: false),
        );
  }

  @override
  Future<void> addExpense(Expense expense) async {
    await _database.insertExpense(
      ExpensesCompanion.insert(
        tanggal: toDateKey(expense.date),
        nominal: expense.amount,
        kategori: expense.category,
        catatan: Value(expense.note),
        dibuatPada: expense.createdAt,
      ),
    );
  }

  @override
  Future<void> deleteExpense(int id) {
    return _database.deleteExpenseById(id);
  }
}
