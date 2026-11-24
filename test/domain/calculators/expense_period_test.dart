import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/domain/calculators/expense_period.dart';
import 'package:upahku/domain/models/expense.dart';

Expense expense(DateTime date, int amount) {
  return Expense(
    date: date,
    amount: amount,
    category: 'Makan',
    createdAt: date,
  );
}

void main() {
  test('periode minggu dimulai Senin dan berakhir Minggu', () {
    final wednesday = DateTime(2026, 11, 25);
    final range = expensePeriodRange(ExpensePeriod.week, wednesday);

    expect(range.start, DateTime(2026, 11, 23));
    expect(range.endExclusive, DateTime(2026, 11, 30));
  });

  test('periode hari dan bulan memakai batas kalender lokal', () {
    final date = DateTime(2026, 12, 31, 18);
    final today = expensePeriodRange(ExpensePeriod.today, date);
    final month = expensePeriodRange(ExpensePeriod.month, date);

    expect(today.start, DateTime(2026, 12, 31));
    expect(today.endExclusive, DateTime(2027, 1, 1));
    expect(month.start, DateTime(2026, 12));
    expect(month.endExclusive, DateTime(2027, 1));
  });

  test('menyaring pengeluaran dan menjumlahkan total', () {
    final items = [
      expense(DateTime(2026, 11, 22), 10000),
      expense(DateTime(2026, 11, 23), 20000),
      expense(DateTime(2026, 11, 25), 30000),
      expense(DateTime(2026, 11, 30), 40000),
    ];

    final week = filterExpensesForPeriod(
      items,
      ExpensePeriod.week,
      DateTime(2026, 11, 25),
    );
    final today = filterExpensesForPeriod(
      items,
      ExpensePeriod.today,
      DateTime(2026, 11, 25),
    );

    expect(week.map((item) => item.amount), [20000, 30000]);
    expect(totalExpenseAmount(week), 50000);
    expect(today.map((item) => item.amount), [30000]);
  });

  test('minggu pada hari Senin tidak mengambil hari Minggu sebelumnya', () {
    final range = expensePeriodRange(
      ExpensePeriod.week,
      DateTime(2026, 11, 23),
    );

    expect(range.start, DateTime(2026, 11, 23));
    expect(range.endExclusive, DateTime(2026, 11, 30));
  });
}
