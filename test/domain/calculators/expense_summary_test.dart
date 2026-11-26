import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/domain/calculators/expense_summary.dart';
import 'package:upahku/domain/models/expense.dart';

Expense expense(DateTime date, int amount, [String category = 'Makan']) {
  return Expense(
    date: date,
    amount: amount,
    category: category,
    createdAt: date,
  );
}

void main() {
  test('total per kategori diurutkan dari terbesar', () {
    final totals = categoryTotals([
      expense(DateTime(2026, 11, 20), 10000, 'Transport'),
      expense(DateTime(2026, 11, 21), 25000),
      expense(DateTime(2026, 11, 22), 5000),
    ]);

    expect(totals.map((item) => item.category), ['Makan', 'Transport']);
    expect(totals.map((item) => item.amount), [30000, 10000]);
  });

  test('tujuh hari terakhir menghitung per hari, urut terlama', () {
    final days = dailySpending(
      [
        expense(DateTime(2026, 11, 24, 8), 18000),
        expense(DateTime(2026, 11, 24, 19), 2000),
        expense(DateTime(2026, 11, 22), 14000),
        expense(DateTime(2026, 11, 18), 99000),
      ],
      DateTime(2026, 11, 24),
      7,
    );

    expect(days, hasLength(7));
    expect(days.first.date, DateTime(2026, 11, 18));
    expect(days.first.amount, 99000);
    expect(days[4].date, DateTime(2026, 11, 22));
    expect(days[4].amount, 14000);
    expect(days.last.amount, 20000);
  });

  test('rata-rata harian minimal satu hari', () {
    expect(
      averageSpendPerDay(
        total: 96000,
        start: DateTime(2026, 11, 24, 18),
        today: DateTime(2026, 11, 24),
      ),
      96000,
    );
    expect(
      averageSpendPerDay(
        total: 96000,
        start: DateTime(2026, 11, 20),
        today: DateTime(2026, 11, 24),
      ),
      19200,
    );
  });
}
