import '../models/expense.dart';

/// Builder: menyusun catatan pengeluaran langkah demi langkah.
class ExpenseBuilder {
  ExpenseBuilder({required this.amount});

  final int amount;
  String? _category;
  String? _note;
  DateTime? _date;
  DateTime? _createdAt;

  ExpenseBuilder category(String value) {
    _category = value;
    return this;
  }

  ExpenseBuilder note(String value) {
    _note = value.trim().isEmpty ? null : value.trim();
    return this;
  }

  ExpenseBuilder date(DateTime value) {
    _date = DateTime(value.year, value.month, value.day);
    return this;
  }

  ExpenseBuilder createdAt(DateTime value) {
    _createdAt = value;
    return this;
  }

  Expense build() {
    final category = _category;
    final date = _date;
    if (amount <= 0) {
      throw ArgumentError.value(amount, 'amount', 'Nominal harus > 0');
    }
    if (category == null || date == null) {
      throw StateError('Kategori dan tanggal wajib diisi');
    }
    return Expense(
      date: date,
      amount: amount,
      category: category,
      note: _note,
      createdAt: _createdAt ?? DateTime.now(),
    );
  }
}
