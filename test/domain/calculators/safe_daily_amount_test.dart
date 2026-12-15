import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/domain/calculators/safe_daily_amount.dart';
import 'package:upahku/domain/models/pay_profile.dart';

void main() {
  group('calculateSafeDailyAmount', () {
    // Rumus inti: (gaji - biaya tetap - tabungan) / jumlah hari siklus.
    test('contoh proposal menghasilkan Rp74.073 per hari', () {
      // Arrange
      const salary = 5357982;
      const fixedCosts = 2600000;
      const savingsPercent = 10;
      final today = DateTime(2026, 11, 25);

      // Act
      final plan = calculateSafeDailyAmount(
        salary: salary,
        fixedCosts: fixedCosts,
        savingsPercent: savingsPercent,
        payday: 25,
        today: today,
      );

      // Assert
      expect(plan.budget.savings, 535798);
      expect(plan.budget.remaining, 2222184);
      expect(plan.cycle.daysRemaining, 30);
      expect(plan.dailyLimit, 74073);
      expect(plan.remainingToday, 74073);
    });

    test('belanja hari ini mengurangi sisa uang aman', () {
      // Arrange
      final today = DateTime(2026, 11, 25);
      const spentToday = 32000;

      // Act
      final plan = calculateSafeDailyAmount(
        salary: 5357982,
        fixedCosts: 2600000,
        savingsPercent: 10,
        payday: 25,
        today: today,
        spentToday: spentToday,
      );

      // Assert
      expect(plan.dailyLimit, 74073);
      expect(plan.remainingToday, 42073);
      expect(plan.isOverToday, isFalse);
    });

    test('biaya tetap melebihi gaji menghasilkan nol dan peringatan', () {
      // Arrange
      final today = DateTime(2026, 11, 25);

      // Act
      final plan = calculateSafeDailyAmount(
        salary: 1000000,
        fixedCosts: 1500000,
        savingsPercent: 10,
        payday: 25,
        today: today,
      );

      // Assert
      expect(plan.budget.remaining, 0);
      expect(plan.dailyLimit, 0);
      expect(plan.remainingToday, 0);
      expect(plan.isOverCommitted, isTrue);
    });

    test('tabungan 0 persen membagi seluruh sisa gaji', () {
      // Arrange
      final today = DateTime(2026, 10, 25);

      // Act
      final plan = calculateSafeDailyAmount(
        salary: 3000000,
        fixedCosts: 0,
        savingsPercent: 0,
        payday: 25,
        today: today,
      );

      // Assert
      expect(plan.budget.savings, 0);
      expect(plan.budget.remaining, 3000000);
      expect(plan.cycle.daysRemaining, 31);
      expect(plan.dailyLimit, 96774);
    });

    test('sisa hari ini tidak pernah negatif saat melewati batas', () {
      // Arrange
      final today = DateTime(2026, 11, 25);
      const spentToday = 100000;

      // Act
      final plan = calculateSafeDailyAmount(
        salary: 5357982,
        fixedCosts: 2600000,
        savingsPercent: 10,
        payday: 25,
        today: today,
        spentToday: spentToday,
      );

      // Assert
      expect(plan.remainingToday, 0);
      expect(plan.isOverToday, isTrue);
    });

    test('belanja sebelumnya mengurangi anggaran hari ini', () {
      // Arrange
      final today = DateTime(2026, 11, 20);
      const spentBeforeToday = 100000;

      // Act
      final plan = calculateSafeDailyAmount(
        salary: 5357982,
        fixedCosts: 2600000,
        savingsPercent: 10,
        payday: 25,
        today: today,
        spentBeforeToday: spentBeforeToday,
      );

      // Assert
      expect(plan.cycle.daysRemaining, 5);
      expect(plan.remainingBudget, 2122184);
      expect(plan.dailyLimit, 424437);
    });

    test('belanja negatif diabaikan dan dihitung nol', () {
      // Arrange
      final today = DateTime(2026, 11, 25);

      // Act
      final plan = calculateSafeDailyAmount(
        salary: 5357982,
        fixedCosts: 2600000,
        savingsPercent: 10,
        payday: 25,
        today: today,
        spentBeforeToday: -50000,
        spentToday: -20000,
      );

      // Assert
      expect(plan.spentBeforeToday, 0);
      expect(plan.spentToday, 0);
      expect(plan.remainingBudget, 2222184);
      expect(plan.dailyLimit, 74073);
      expect(plan.remainingToday, 74073);
    });

    test('belanja sebelumnya melebihi anggaran membuat uang aman nol', () {
      // Arrange
      final today = DateTime(2026, 11, 25);

      // Act
      final plan = calculateSafeDailyAmount(
        salary: 1000000,
        fixedCosts: 0,
        savingsPercent: 0,
        payday: 25,
        today: today,
        spentBeforeToday: 1500000,
      );

      // Assert
      expect(plan.remainingBudget, 0);
      expect(plan.dailyLimit, 0);
      expect(plan.remainingToday, 0);
    });

    test('belanja tepat sebesar batas harian belum dianggap melewati batas', () {
      // Arrange
      final today = DateTime(2026, 11, 25);
      const exactLimit = 74073;

      // Act
      final plan = calculateSafeDailyAmount(
        salary: 5357982,
        fixedCosts: 2600000,
        savingsPercent: 10,
        payday: 25,
        today: today,
        spentToday: exactLimit,
      );

      // Assert
      expect(plan.dailyLimit, 74073);
      expect(plan.remainingToday, 0);
      expect(plan.isOverToday, isFalse);
    });

    test('pola gajian mingguan memakai tujuh hari sebagai siklus', () {
      // Arrange: 25 November 2026 adalah hari Rabu (weekday 3).
      final today = DateTime(2026, 11, 25);

      // Act
      final plan = calculateSafeDailyAmount(
        salary: 700000,
        fixedCosts: 0,
        savingsPercent: 0,
        payday: 3,
        today: today,
        pattern: PayPattern.weekly,
      );

      // Assert
      expect(plan.cycle.daysRemaining, 7);
      expect(plan.dailyLimit, 100000);
      expect(plan.remainingToday, 100000);
    });
  });
}
