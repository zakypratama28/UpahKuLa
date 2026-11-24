import '../../core/date/calendar.dart';
import '../models/expense.dart';

class CategoryTotal {
  const CategoryTotal({required this.category, required this.amount});

  final String category;
  final int amount;
}

class DailySpend {
  const DailySpend({required this.date, required this.amount});

  final DateTime date;
  final int amount;
}

/// Total pengeluaran per kategori, terbesar lebih dulu.
List<CategoryTotal> categoryTotals(List<Expense> expenses) {
  final map = <String, int>{};
  for (final expense in expenses) {
    map[expense.category] = (map[expense.category] ?? 0) + expense.amount;
  }
  final totals = map.entries
      .map((entry) => CategoryTotal(category: entry.key, amount: entry.value))
      .toList();
  totals.sort((a, b) => b.amount.compareTo(a.amount));
  return totals;
}

/// Pengeluaran [days] hari terakhir sampai [endInclusive], urut dari terlama.
List<DailySpend> dailySpending(
  List<Expense> expenses,
  DateTime endInclusive,
  int days,
) {
  final end = dateOnly(endInclusive);
  final result = <DailySpend>[];
  for (var offset = days - 1; offset >= 0; offset--) {
    final date = addDays(end, -offset);
    final key = toDateKey(date);
    final amount = expenses
        .where((expense) => toDateKey(expense.date) == key)
        .fold<int>(0, (total, expense) => total + expense.amount);
    result.add(DailySpend(date: date, amount: amount));
  }
  return result;
}

/// Rata-rata harian dari [start] sampai hari ini (minimal satu hari).
int averageSpendPerDay({
  required int total,
  required DateTime start,
  required DateTime today,
}) {
  final days = dateOnly(today).difference(dateOnly(start)).inDays + 1;
  if (days <= 0) return total;
  return total ~/ days;
}
