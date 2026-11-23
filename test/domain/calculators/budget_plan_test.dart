import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/domain/calculators/budget_plan.dart';

void main() {
  group('calculateBudgetPlan', () {
    test('contoh proposal menyisakan Rp2.222.184 setelah tabungan', () {
      final plan = calculateBudgetPlan(
        salary: 5357982,
        fixedCosts: 2600000,
        savingsPercent: 10,
      );

      expect(plan.savings, 535798);
      expect(plan.remaining, 2222184);
      expect(plan.isOverCommitted, isFalse);
    });

    test('tabungan 0 persen tidak memotong anggaran', () {
      final plan = calculateBudgetPlan(
        salary: 3000000,
        fixedCosts: 500000,
        savingsPercent: 0,
      );

      expect(plan.savings, 0);
      expect(plan.remaining, 2500000);
    });

    test('biaya tetap berlebih menghasilkan sisa nol dan penanda', () {
      final plan = calculateBudgetPlan(
        salary: 1000000,
        fixedCosts: 1500000,
        savingsPercent: 10,
      );

      expect(plan.savings, 100000);
      expect(plan.remaining, 0);
      expect(plan.isOverCommitted, isTrue);
    });

    test('masukan negatif dianggap nol dan persen dibatasi', () {
      final plan = calculateBudgetPlan(
        salary: -500000,
        fixedCosts: -100000,
        savingsPercent: 150,
      );

      expect(plan.salary, 0);
      expect(plan.fixedCosts, 0);
      expect(plan.savingsPercent, 100);
      expect(plan.savings, 0);
      expect(plan.remaining, 0);
      expect(plan.isOverCommitted, isFalse);
    });
  });
}
