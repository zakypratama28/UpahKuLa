import '../../core/date/calendar.dart';
import '../models/expense.dart';

enum ExpensePeriod { today, week, month }

class ExpenseDateRange {
  const ExpenseDateRange({required this.start, required this.endExclusive});

  final DateTime start;
  final DateTime endExclusive;
}

/// Rentang periode Riwayat. Minggu dimulai pada hari Senin.
ExpenseDateRange expensePeriodRange(ExpensePeriod period, DateTime today) {
  final date = dateOnly(today);
  return switch (period) {
    ExpensePeriod.today => ExpenseDateRange(
      start: date,
      endExclusive: addDays(date, 1),
    ),
    ExpensePeriod.week => ExpenseDateRange(
      start: addDays(date, -(date.weekday - DateTime.monday)),
      endExclusive: addDays(date, 7 - (date.weekday - DateTime.monday)),
    ),
    ExpensePeriod.month => ExpenseDateRange(
      start: DateTime(date.year, date.month),
      endExclusive: DateTime(date.year, date.month + 1),
    ),
  };
}

List<Expense> filterExpensesForPeriod(
  List<Expense> expenses,
  ExpensePeriod period,
  DateTime today,
) {
  final range = expensePeriodRange(period, today);
  return expenses
      .where((expense) {
        final date = dateOnly(expense.date);
        return !date.isBefore(range.start) && date.isBefore(range.endExclusive);
      })
      .toList(growable: false);
}

int totalExpenseAmount(List<Expense> expenses) {
  return expenses.fold<int>(0, (total, expense) => total + expense.amount);
}
