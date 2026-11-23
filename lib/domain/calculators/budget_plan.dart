class BudgetPlan {
  const BudgetPlan({
    required this.salary,
    required this.fixedCosts,
    required this.savingsPercent,
    required this.savings,
    required this.remaining,
  });

  final int salary;
  final int fixedCosts;
  final int savingsPercent;
  final int savings;
  final int remaining;

  /// Biaya tetap dan tabungan menghabiskan seluruh gaji.
  bool get isOverCommitted => salary > 0 && remaining <= 0;
}

/// Tabungan dibulatkan ke Rupiah terdekat, lalu sisa anggaran dihitung.
BudgetPlan calculateBudgetPlan({
  required int salary,
  required int fixedCosts,
  required int savingsPercent,
}) {
  final safeSalary = salary < 0 ? 0 : salary;
  final safeFixedCosts = fixedCosts < 0 ? 0 : fixedCosts;
  final safePercent = savingsPercent.clamp(0, 100);
  final savings = (safeSalary * safePercent / 100).round();
  final remaining = safeSalary - safeFixedCosts - savings;
  return BudgetPlan(
    salary: safeSalary,
    fixedCosts: safeFixedCosts,
    savingsPercent: safePercent,
    savings: savings,
    remaining: remaining < 0 ? 0 : remaining,
  );
}
