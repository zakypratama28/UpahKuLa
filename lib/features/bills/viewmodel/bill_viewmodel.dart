import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/date/calendar.dart';
import '../../../core/params/expense_categories.dart';
import '../../../data/repositories/bill_repository.dart';
import '../../../data/repositories/expense_repository.dart';
import '../../../domain/models/bill.dart';
import '../../../domain/models/expense.dart';
import '../../settings/viewmodel/settings_viewmodel.dart';

/// ViewModel tagihan: CRUD, tandai lunas (sekaligus mencatat pengeluaran),
/// dan ulangi bulan depan.
class BillViewModel extends ChangeNotifier {
  BillViewModel(this._repository, this._expenses, this._settings, this._now) {
    _subscription = _repository.watchAll().listen(_onData, onError: _onError);
  }

  final BillRepository _repository;
  final ExpenseRepository _expenses;
  final SettingsViewModel _settings;
  final DateTime Function() _now;
  StreamSubscription<List<Bill>>? _subscription;

  List<Bill> _bills = const [];
  bool _isLoading = true;
  String? _error;

  List<Bill> get bills => List.unmodifiable(_bills);
  bool get isLoading => _isLoading;
  String? get error => _error;
  DateTime get today => dateOnly(_now());

  void _onData(List<Bill> items) {
    _bills = items;
    _isLoading = false;
    _error = null;
    notifyListeners();
  }

  void _onError(Object error, StackTrace stackTrace) {
    _isLoading = false;
    _error = 'Tagihan belum bisa dimuat.';
    notifyListeners();
  }

  Future<Bill?> getById(int id) async {
    for (final bill in _bills) {
      if (bill.id == id) return bill;
    }
    final items = await _repository.watchAll().first;
    for (final bill in items) {
      if (bill.id == id) return bill;
    }
    return null;
  }

  Future<bool> add(Bill bill) async {
    try {
      await _repository.add(bill);
      await _settings.syncSchedules();
      return true;
    } on Object {
      _error = 'Tagihan belum tersimpan. Coba lagi.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> update(Bill bill) async {
    try {
      await _repository.update(bill);
      await _settings.syncSchedules();
      return true;
    } on Object {
      _error = 'Perubahan belum tersimpan. Coba lagi.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> delete(Bill bill) async {
    final id = bill.id;
    if (id == null) return false;
    try {
      await _repository.delete(id);
      await _settings.syncSchedules();
      return true;
    } on Object {
      return false;
    }
  }

  Future<bool> markPaid(Bill bill) async {
    final id = bill.id;
    if (id == null || bill.paid) return false;
    try {
      final now = _now();
      await _repository.markPaid(id, now);
      await _expenses.addExpense(
        Expense(
          date: dateOnly(now),
          amount: bill.amount,
          category: ExpenseCategories.kebutuhanHarian,
          note: bill.name,
          createdAt: now,
        ),
      );
      await _settings.syncSchedules();
      return true;
    } on Object {
      _error = 'Tagihan belum bisa ditandai lunas.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> repeatNextMonth(Bill bill) async {
    try {
      await _repository.add(bill.repeatNextMonth());
      await _settings.syncSchedules();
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
