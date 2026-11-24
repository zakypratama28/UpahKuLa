import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/domain/calculators/seven_day_spending.dart';
import 'package:upahku/domain/models/expense.dart';

Expense expense(int day, int amount, {int month = 11, int year = 2026}) {
  return Expense(
    date: DateTime(year, month, day),
    amount: amount,
    category: 'Makan',
    createdAt: DateTime(year, month, day, 12),
  );
}

void main() {
  test('mengambil tujuh hari penuh sebelum hari ini', () {
    final days = calculateSevenDaySpending([
      expense(13, 999999),
      expense(14, 14000),
      expense(15, 69000),
      expense(20, 74000),
      expense(21, 32000),
    ], DateTime(2026, 11, 21, 12));

    expect(days, hasLength(7));
    expect(days.first.date, DateTime(2026, 11, 14));
    expect(days.last.date, DateTime(2026, 11, 20));
    expect(days.map((day) => day.amount), [14000, 69000, 0, 0, 0, 0, 74000]);
    expect(averageDailySpending(days), 22429);
  });

  test('dapat menyertakan hari ini bila diminta', () {
    final days = calculateSevenDaySpending(
      [expense(21, 32000)],
      DateTime(2026, 11, 21),
      includeToday: true,
    );

    expect(days.first.date, DateTime(2026, 11, 15));
    expect(days.last.date, DateTime(2026, 11, 21));
    expect(days.last.amount, 32000);
  });

  test('tetap benar melewati pergantian tahun', () {
    final days = calculateSevenDaySpending([
      Expense(
        date: DateTime(2026, 12, 31),
        amount: 50000,
        category: 'Makan',
        createdAt: DateTime(2026, 12, 31, 12),
      ),
      Expense(
        date: DateTime(2027, 1, 1),
        amount: 25000,
        category: 'Transport',
        createdAt: DateTime(2027, 1, 1, 12),
      ),
    ], DateTime(2027, 1, 2));

    expect(days.first.date, DateTime(2026, 12, 26));
    expect(days.last.date, DateTime(2027, 1, 1));
    expect(days[5].amount, 50000);
    expect(days[6].amount, 25000);
  });
}
