class PayProfile {
  const PayProfile({
    required this.salary,
    required this.payday,
    required this.savingsPercent,
  });

  final int salary;
  final int payday;
  final int savingsPercent;

  PayProfile copyWith({int? salary, int? payday, int? savingsPercent}) {
    return PayProfile(
      salary: salary ?? this.salary,
      payday: payday ?? this.payday,
      savingsPercent: savingsPercent ?? this.savingsPercent,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PayProfile &&
        other.salary == salary &&
        other.payday == payday &&
        other.savingsPercent == savingsPercent;
  }

  @override
  int get hashCode => Object.hash(salary, payday, savingsPercent);
}
