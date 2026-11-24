import '../../core/date/calendar.dart';
import '../models/expense.dart';

class DailySpending {
  const DailySpending({required this.date, required this.amount});

  final DateTime date;
  final int amount;
}

/// Belanja tujuh hari penuh terakhir. Secara bawaan hari ini belum ikut
/// dihitung sehingga grafik menampilkan tujuh hari yang sudah selesai.
List<DailySpending> calculateSevenDaySpending(
  List<Expense> expenses,
  DateTime today, {
  bool includeToday = false,
}) {
  final lastDay = includeToday ? dateOnly(today) : addDays(dateOnly(today), -1);
  final firstDay = addDays(lastDay, -6);
  final totals = <int, int>{};
  for (final expense in expenses) {
    final key = toDateKey(expense.date);
    totals[key] = (totals[key] ?? 0) + expense.amount;
  }
  return List<DailySpending>.generate(7, (index) {
    final date = addDays(firstDay, index);
    return DailySpending(date: date, amount: totals[toDateKey(date)] ?? 0);
  }, growable: false);
}

int averageDailySpending(List<DailySpending> days) {
  if (days.isEmpty) return 0;
  final total = days.fold<int>(0, (sum, day) => sum + day.amount);
  return (total / days.length).ceil();
}
