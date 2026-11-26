import 'budget_plan.dart';
import '../models/pay_profile.dart';
import 'pay_cycle.dart';

class SafeDailyAmount {
  const SafeDailyAmount({
    required this.cycle,
    required this.budget,
    required this.remainingBudget,
    required this.spentBeforeToday,
    required this.spentToday,
    required this.dailyLimit,
    required this.remainingToday,
  });

  final PayCycle cycle;
  final BudgetPlan budget;
  final int remainingBudget;
  final int spentBeforeToday;
  final int spentToday;
  final int dailyLimit;
  final int remainingToday;

  bool get isOverCommitted => budget.isOverCommitted;
  bool get isOverToday => spentToday > dailyLimit;
}

/// Uang aman hari ini dihitung dari sisa anggaran siklus sebelum hari ini
/// dibagi jumlah hari yang tersisa. Belanja yang tidak terpakai otomatis
/// terbawa ke hari berikutnya.
SafeDailyAmount calculateSafeDailyAmount({
  required int salary,
  required int fixedCosts,
  required int savingsPercent,
  required int payday,
  required DateTime today,
  int spentBeforeToday = 0,
  int spentToday = 0,
  PayPattern pattern = PayPattern.monthly,
  int secondPayday = 15,
}) {
  final budget = calculateBudgetPlan(
    salary: salary,
    fixedCosts: fixedCosts,
    savingsPercent: savingsPercent,
  );
  final cycle = PayCycle.forPattern(
    pattern: pattern,
    today: today,
    payday: payday,
    secondPayday: secondPayday,
  );
  final safeSpentBefore = spentBeforeToday < 0 ? 0 : spentBeforeToday;
  final safeSpentToday = spentToday < 0 ? 0 : spentToday;
  final rawRemaining = budget.remaining - safeSpentBefore;
  final remainingBudget = rawRemaining < 0 ? 0 : rawRemaining;

  final dailyLimit = remainingBudget == 0 || cycle.daysRemaining <= 0
      ? 0
      : (remainingBudget / cycle.daysRemaining).round();
  final rawToday = dailyLimit - safeSpentToday;
  final remainingToday = rawToday < 0 ? 0 : rawToday;

  return SafeDailyAmount(
    cycle: cycle,
    budget: budget,
    remainingBudget: remainingBudget,
    spentBeforeToday: safeSpentBefore,
    spentToday: safeSpentToday,
    dailyLimit: dailyLimit,
    remainingToday: remainingToday,
  );
}
