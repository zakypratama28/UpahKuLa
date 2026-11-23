import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../domain/models/expense.dart';

class AddExpenseState {
  const AddExpenseState({
    this.amount = 0,
    this.category,
    this.note = '',
    this.isSaving = false,
    this.error,
  });

  final int amount;
  final String? category;
  final String note;
  final bool isSaving;
  final String? error;

  bool get isValid => category != null && amount > 0;

  AddExpenseState copyWith({
    int? amount,
    String? category,
    String? note,
    bool? isSaving,
    String? error,
    bool clearError = false,
  }) {
    return AddExpenseState(
      amount: amount ?? this.amount,
      category: category ?? this.category,
      note: note ?? this.note,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

final addExpenseViewModelProvider =
    NotifierProvider<AddExpenseViewModel, AddExpenseState>(
      AddExpenseViewModel.new,
      isAutoDispose: true,
    );

class AddExpenseViewModel extends Notifier<AddExpenseState> {
  @override
  AddExpenseState build() => const AddExpenseState();

  void updateAmount(int value) {
    state = state.copyWith(amount: value, clearError: true);
  }

  void selectCategory(String value) {
    state = state.copyWith(category: value, clearError: true);
  }

  void updateNote(String value) {
    state = state.copyWith(note: value, clearError: true);
  }

  Future<bool> save() async {
    if (!state.isValid) return false;
    state = state.copyWith(isSaving: true, clearError: true);
    try {
      final now = ref.read(nowProvider)();
      final cleanNote = state.note.trim();
      await ref
          .read(expenseRepositoryProvider)
          .addExpense(
            Expense(
              date: now,
              amount: state.amount,
              category: state.category!,
              note: cleanNote.isEmpty ? null : cleanNote,
              createdAt: now,
            ),
          );
      state = state.copyWith(isSaving: false);
      return true;
    } on Object {
      state = state.copyWith(
        isSaving: false,
        error: 'Catatan belum tersimpan. Coba lagi.',
      );
      return false;
    }
  }
}
