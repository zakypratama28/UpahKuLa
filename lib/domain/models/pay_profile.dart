enum PayPattern { monthly, twiceMonthly, weekly }

class PayProfile {
  const PayProfile({
    required this.salary,
    required this.payday,
    required this.savingsPercent,
    this.pattern = PayPattern.monthly,
    this.secondPayday = 15,
  });

  final int salary;

  /// Bulanan/dua kali: tanggal 1-31. Mingguan: hari 1-7 (Senin-Minggu).
  final int payday;
  final int savingsPercent;
  final PayPattern pattern;
  final int secondPayday;

  PayProfile copyWith({
    int? salary,
    int? payday,
    int? savingsPercent,
    PayPattern? pattern,
    int? secondPayday,
  }) {
    return PayProfile(
      salary: salary ?? this.salary,
      payday: payday ?? this.payday,
      savingsPercent: savingsPercent ?? this.savingsPercent,
      pattern: pattern ?? this.pattern,
      secondPayday: secondPayday ?? this.secondPayday,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PayProfile &&
        other.salary == salary &&
        other.payday == payday &&
        other.savingsPercent == savingsPercent &&
        other.pattern == pattern &&
        other.secondPayday == secondPayday;
  }

  @override
  int get hashCode =>
      Object.hash(salary, payday, savingsPercent, pattern, secondPayday);
}
