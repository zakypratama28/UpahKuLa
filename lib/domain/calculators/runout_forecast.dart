class RunoutForecast {
  const RunoutForecast({
    required this.estimatedRunout,
    required this.averageDailySpend,
    required this.daysBeforePayday,
    required this.atRisk,
  });

  final DateTime? estimatedRunout;
  final int averageDailySpend;
  final int daysBeforePayday;
  final bool atRisk;
}

/// Perkiraan kapan uang habis memakai rata-rata belanja beberapa hari
/// terakhir. Fungsi murni agar mudah diuji dan tidak bergantung pada Flutter.
RunoutForecast calculateRunoutForecast({
  required DateTime today,
  required DateTime nextPayday,
  required int remainingBudget,
  required int dailyLimit,
  required List<int> recentSpending,
}) {
  final safeBudget = remainingBudget < 0 ? 0 : remainingBudget;
  final days = recentSpending.isEmpty ? 0 : recentSpending.length;
  final total = recentSpending.fold<int>(0, (sum, value) => sum + value);
  final average = days == 0 ? 0 : (total / days).ceil();

  if (safeBudget == 0) {
    return RunoutForecast(
      estimatedRunout: today,
      averageDailySpend: average,
      daysBeforePayday: nextPayday.difference(today).inDays,
      atRisk: true,
    );
  }
  if (average <= 0 || dailyLimit <= 0) {
    return const RunoutForecast(
      estimatedRunout: null,
      averageDailySpend: 0,
      daysBeforePayday: 0,
      atRisk: false,
    );
  }

  final daysUntilRunout = safeBudget ~/ average;
  final runout = today.add(Duration(days: daysUntilRunout));
  final before = nextPayday.difference(runout).inDays;
  final atRisk = runout.isBefore(nextPayday);
  return RunoutForecast(
    estimatedRunout: atRisk ? runout : null,
    averageDailySpend: average,
    daysBeforePayday: atRisk ? before : 0,
    atRisk: atRisk,
  );
}
