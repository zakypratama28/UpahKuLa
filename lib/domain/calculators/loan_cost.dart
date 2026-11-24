class LoanCost {
  const LoanCost({
    required this.principal,
    required this.totalRepayment,
    required this.tenorDays,
    required this.totalCost,
    required this.costPercent,
    required this.annualSimplePercent,
    required this.safeDays,
    required this.hasSafeDays,
  });

  final int principal;
  final int totalRepayment;
  final int tenorDays;
  final int totalCost;
  final double costPercent;
  final double annualSimplePercent;
  final double safeDays;
  final bool hasSafeDays;
}

/// Biaya pinjaman memakai bunga sederhana, bukan bunga majemuk.
/// Mengembalikan null bila input belum masuk akal.
LoanCost? calculateLoanCost({
  required int principal,
  required int totalRepayment,
  required int tenorDays,
  required int safeDailyAmount,
}) {
  if (principal <= 0 || totalRepayment < principal || tenorDays <= 0) {
    return null;
  }
  final totalCost = totalRepayment - principal;
  final costPercent = totalCost / principal * 100;
  final annualSimplePercent = costPercent * 365 / tenorDays;
  final hasSafeDays = safeDailyAmount > 0;
  return LoanCost(
    principal: principal,
    totalRepayment: totalRepayment,
    tenorDays: tenorDays,
    totalCost: totalCost,
    costPercent: costPercent,
    annualSimplePercent: annualSimplePercent,
    safeDays: hasSafeDays ? totalRepayment / safeDailyAmount : 0,
    hasSafeDays: hasSafeDays,
  );
}
