import 'package:flutter/foundation.dart';

import '../../../core/date/calendar.dart';
import '../../../data/repositories/expense_repository.dart';
import '../../../domain/builders/expense_builder.dart';
import '../../../domain/models/expense.dart';

class AddExpenseState {
  const AddExpenseState({
    this.amount = 0,
    this.category,
    this.note = '',
    this.date,
    this.editingId,
    this.createdAt,
    this.isSaving = false,
    this.isLoading = false,
    this.error,
  });

  final int amount;
  final String? category;
  final String note;
  final DateTime? date;
  final int? editingId;
  final DateTime? createdAt;
  final bool isSaving;
  final bool isLoading;
  final String? error;

  bool get isValid => category != null && amount > 0;
  bool get isEditing => editingId != null;

  AddExpenseState copyWith({
    int? amount,
    String? category,
    String? note,
    DateTime? date,
    int? editingId,
    DateTime? createdAt,
    bool? isSaving,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return AddExpenseState(
      amount: amount ?? this.amount,
      category: category ?? this.category,
      note: note ?? this.note,
      date: date ?? this.date,
      editingId: editingId ?? this.editingId,
      createdAt: createdAt ?? this.createdAt,
      isSaving: isSaving ?? this.isSaving,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class AddExpenseViewModel extends ChangeNotifier {
  AddExpenseViewModel(this._repository, this._now);

  final ExpenseRepository _repository;
  final DateTime Function() _now;

  AddExpenseState _state = const AddExpenseState();
  AddExpenseState get state => _state;

  DateTime get today => dateOnly(_now());

  void reset() {
    _state = AddExpenseState(date: today);
    notifyListeners();
  }

  Future<void> loadForEdit(int id) async {
    _state = const AddExpenseState(isLoading: true);
    notifyListeners();
    try {
      final expense = await _repository.getExpense(id);
      if (expense == null) {
        _state = const AddExpenseState(
          isLoading: false,
          error: 'Catatan tidak ditemukan.',
        );
        notifyListeners();
        return;
      }
      _state = AddExpenseState(
        amount: expense.amount,
        category: expense.category,
        note: expense.note ?? '',
        date: expense.date,
        editingId: expense.id,
        createdAt: expense.createdAt,
      );
      notifyListeners();
    } on Object {
      _state = const AddExpenseState(
        isLoading: false,
        error: 'Catatan belum bisa dimuat.',
      );
      notifyListeners();
    }
  }

  void updateAmount(int value) {
    _state = _state.copyWith(amount: value, clearError: true);
    notifyListeners();
  }

  void selectCategory(String value) {
    _state = _state.copyWith(category: value, clearError: true);
    notifyListeners();
  }

  void updateNote(String value) {
    _state = _state.copyWith(note: value, clearError: true);
    notifyListeners();
  }

  void updateDate(DateTime value) {
    _state = _state.copyWith(date: dateOnly(value), clearError: true);
    notifyListeners();
  }

  Future<bool> save() async {
    if (!_state.isValid) return false;
    _state = _state.copyWith(isSaving: true, clearError: true);
    notifyListeners();
    try {
      final now = _now();
      final cleanNote = _state.note.trim();
      final date = _state.date ?? dateOnly(now);
      final editingId = _state.editingId;
      if (editingId != null) {
        await _repository.updateExpense(
          Expense(
            id: editingId,
            date: date,
            amount: _state.amount,
            category: _state.category!,
            note: cleanNote.isEmpty ? null : cleanNote,
            createdAt: _state.createdAt ?? now,
          ),
        );
      } else {
        await _repository.addExpense(
          ExpenseBuilder(amount: _state.amount)
              .category(_state.category!)
              .note(cleanNote)
              .date(date)
              .createdAt(now)
              .build(),
        );
      }
      _state = _state.copyWith(isSaving: false);
      notifyListeners();
      return true;
    } on Object {
      _state = _state.copyWith(
        isSaving: false,
        error: 'Catatan belum tersimpan. Coba lagi.',
      );
      notifyListeners();
      return false;
    }
  }
}
