import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/domain/calculators/safe_daily_amount.dart';

void main() {
  group('calculateSafeDailyAmount', () {
    test('contoh proposal menghasilkan Rp74.073 per hari', () {
      final plan = calculateSafeDailyAmount(
        salary: 5357982,
        fixedCosts: 2600000,
        savingsPercent: 10,
        payday: 25,
        today: DateTime(2026, 11, 25),
      );

      expect(plan.budget.savings, 535798);
      expect(plan.budget.remaining, 2222184);
      expect(plan.cycle.daysRemaining, 30);
      expect(plan.dailyLimit, 74073);
      expect(plan.remainingToday, 74073);
    });

    test('belanja hari ini mengurangi sisa uang aman', () {
      final plan = calculateSafeDailyAmount(
        salary: 5357982,
        fixedCosts: 2600000,
        savingsPercent: 10,
        payday: 25,
        today: DateTime(2026, 11, 25),
        spentToday: 32000,
      );

      expect(plan.dailyLimit, 74073);
      expect(plan.remainingToday, 42073);
      expect(plan.isOverToday, isFalse);
    });

    test('biaya tetap melebihi gaji menghasilkan nol dan peringatan', () {
      final plan = calculateSafeDailyAmount(
        salary: 1000000,
        fixedCosts: 1500000,
        savingsPercent: 10,
        payday: 25,
        today: DateTime(2026, 11, 25),
      );

      expect(plan.budget.remaining, 0);
      expect(plan.dailyLimit, 0);
      expect(plan.remainingToday, 0);
      expect(plan.isOverCommitted, isTrue);
    });

    test('tabungan 0 persen membagi seluruh sisa gaji', () {
      final plan = calculateSafeDailyAmount(
        salary: 3000000,
        fixedCosts: 0,
        savingsPercent: 0,
        payday: 25,
        today: DateTime(2026, 10, 25),
      );

      expect(plan.budget.savings, 0);
      expect(plan.budget.remaining, 3000000);
      expect(plan.cycle.daysRemaining, 31);
      expect(plan.dailyLimit, 96774);
    });

    test('sisa hari ini tidak pernah negatif saat melewati batas', () {
      final plan = calculateSafeDailyAmount(
        salary: 5357982,
        fixedCosts: 2600000,
        savingsPercent: 10,
        payday: 25,
        today: DateTime(2026, 11, 25),
        spentToday: 100000,
      );

      expect(plan.remainingToday, 0);
      expect(plan.isOverToday, isTrue);
    });

    test('belanja sebelumnya mengurangi anggaran hari ini', () {
      final plan = calculateSafeDailyAmount(
        salary: 5357982,
        fixedCosts: 2600000,
        savingsPercent: 10,
        payday: 25,
        today: DateTime(2026, 11, 20),
        spentBeforeToday: 100000,
      );

      expect(plan.cycle.daysRemaining, 5);
      expect(plan.remainingBudget, 2122184);
      expect(plan.dailyLimit, 424437);
    });
  });
}
