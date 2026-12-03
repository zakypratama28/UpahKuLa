import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/date/calendar.dart';
import '../../../data/repositories/expense_repository.dart';
import '../../../domain/calculators/expense_period.dart';
import '../../../domain/models/expense.dart';

class ExpenseDayGroup {
  const ExpenseDayGroup({
    required this.date,
    required this.items,
    required this.total,
  });

  final DateTime date;
  final List<Expense> items;
  final int total;
}

/// ViewModel daftar pengeluaran: pencarian, filter periode, total,
/// pengelompokan per hari, serta hapus + urungkan.
class ExpenseViewModel extends ChangeNotifier {
  ExpenseViewModel(this._repository, this._now) {
    _subscription = _repository.watchAllExpenses().listen(
      _onData,
      onError: _onError,
    );
  }

  final ExpenseRepository _repository;
  final DateTime Function() _now;
  StreamSubscription<List<Expense>>? _subscription;

  List<Expense> _allItems = const [];
  bool _isLoading = true;
  String? _error;
  String _query = '';
  ExpensePeriod _period = ExpensePeriod.week;
  Expense? _lastDeleted;

  List<Expense> get allItems => List.unmodifiable(_allItems);
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get query => _query;
  ExpensePeriod get period => _period;
  DateTime get today => dateOnly(_now());
  bool get hasDeleted => _lastDeleted != null;

  List<Expense> get items {
    final query = _query.trim().toLowerCase();
    final searched = query.isEmpty
        ? _allItems
        : _allItems
              .where(
                (expense) =>
                    (expense.note ?? '').toLowerCase().contains(query) ||
                    expense.category.toLowerCase().contains(query),
              )
              .toList(growable: false);
    return filterExpensesForPeriod(searched, _period, _now());
  }

  int get total => totalExpenseAmount(items);

  List<ExpenseDayGroup> get groups {
    final map = <int, List<Expense>>{};
    for (final expense in items) {
      map.putIfAbsent(toDateKey(expense.date), () => []).add(expense);
    }
    final groups = map.entries.map((entry) {
      final sorted = List<Expense>.of(entry.value)
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return ExpenseDayGroup(
        date: fromDateKey(entry.key),
        items: List.unmodifiable(sorted),
        total: totalExpenseAmount(sorted),
      );
    }).toList();
    groups.sort((a, b) => b.date.compareTo(a.date));
    return groups;
  }

  void setQuery(String value) {
    if (_query == value) return;
    _query = value;
    notifyListeners();
  }

  void setPeriod(ExpensePeriod value) {
    if (_period == value) return;
    _period = value;
    notifyListeners();
  }

  void _onData(List<Expense> items) {
    _allItems = items;
    _isLoading = false;
    _error = null;
    notifyListeners();
  }

  void _onError(Object error, StackTrace stackTrace) {
    _isLoading = false;
    _error = 'Riwayat belum bisa dimuat.';
    notifyListeners();
  }

  Expense? findById(int id) {
    for (final expense in _allItems) {
      if (expense.id == id) return expense;
    }
    return null;
  }

  Future<Expense?> getById(int id) async {
    return findById(id) ?? await _repository.getExpense(id);
  }

  Future<bool> update(Expense expense) async {
    try {
      await _repository.updateExpense(expense);
      return true;
    } on Object {
      return false;
    }
  }

  Future<bool> delete(Expense expense) async {
    final id = expense.id;
    if (id == null) return false;
    try {
      await _repository.deleteExpense(id);
      _lastDeleted = expense;
      notifyListeners();
      return true;
    } on Object {
      return false;
    }
  }

  Future<bool> undoDelete() async {
    final expense = _lastDeleted;
    if (expense == null) return false;
    try {
      await _repository.addExpense(
        Expense(
          date: expense.date,
          amount: expense.amount,
          category: expense.category,
          note: expense.note,
          createdAt: expense.createdAt,
        ),
      );
      _lastDeleted = null;
      notifyListeners();
      return true;
    } on Object {
      return false;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
