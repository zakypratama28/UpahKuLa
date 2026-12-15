import 'package:drift/drift.dart';

import '../../core/date/calendar.dart';
import '../../core/session/session_manager.dart';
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
  DriftExpenseRepository(this._database, this._session);

  final AppDatabase _database;
  final SessionManager _session;

  @override
  Stream<List<Expense>> watchExpensesBetween(
    DateTime startInclusive,
    DateTime endExclusive,
  ) {
    final startKey = toDateKey(startInclusive);
    final endKey = toDateKey(endExclusive);
    return _session.watchForUser(
      (userId) => _database
          .watchExpensesBetweenKeys(userId, startKey, endKey)
          .map((rows) => rows.map(_toExpense).toList(growable: false)),
      const <Expense>[],
    );
  }

  @override
  Stream<List<Expense>> watchAllExpenses() {
    return _session.watchForUser(
      (userId) => _database
          .watchAllExpensesForUser(userId)
          .map((rows) => rows.map(_toExpense).toList(growable: false)),
      const <Expense>[],
    );
  }

  @override
  Future<Expense?> getExpense(int id) async {
    final userId = _session.currentUserId;
    if (userId == null) return null;
    final row = await _database.getExpenseById(id, userId);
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
    final userId = _session.currentUserId;
    if (userId == null) return;
    await _database.insertExpense(
      ExpensesCompanion.insert(
        userId: Value(userId),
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
    final userId = _session.currentUserId;
    if (id == null || userId == null) return;
    await _database.updateExpense(id, userId, _toCompanion(expense));
  }

  @override
  Future<void> deleteExpense(int id) async {
    final userId = _session.currentUserId;
    if (userId == null) return;
    await _database.deleteExpenseById(id, userId);
  }
}
