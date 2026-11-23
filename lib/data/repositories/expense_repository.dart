import 'package:drift/drift.dart';

import '../../core/date/calendar.dart';
import '../../domain/models/expense.dart';
import '../db/app_database.dart';

abstract interface class ExpenseRepository {
  Stream<List<Expense>> watchExpensesBetween(
    DateTime startInclusive,
    DateTime endExclusive,
  );

  Stream<List<Expense>> watchAllExpenses();

  Future<Expense?> getExpense(int id);

  Future<void> addExpense(Expense expense);

  Future<void> updateExpense(Expense expense);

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
  Stream<List<Expense>> watchAllExpenses() {
    return _database.watchAllExpenses().map(
      (rows) => rows.map(_toExpense).toList(growable: false),
    );
  }

  @override
  Future<Expense?> getExpense(int id) async {
    final row = await _database.getExpenseById(id);
    return row == null ? null : _toExpense(row);
  }

  Expense _toExpense(ExpenseRow row) {
    return Expense(
      id: row.id,
      date: fromDateKey(row.tanggal),
      amount: row.nominal,
      category: row.kategori,
      note: row.catatan,
      createdAt: row.dibuatPada,
    );
  }

  ExpensesCompanion _toCompanion(Expense expense) {
    return ExpensesCompanion(
      tanggal: Value(toDateKey(expense.date)),
      nominal: Value(expense.amount),
      kategori: Value(expense.category),
      catatan: Value(expense.note),
      dibuatPada: Value(expense.createdAt),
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
  Future<void> updateExpense(Expense expense) async {
    final id = expense.id;
    if (id == null) return;
    await _database.updateExpense(id, _toCompanion(expense));
  }

  @override
  Future<void> deleteExpense(int id) {
    return _database.deleteExpenseById(id);
  }
}
