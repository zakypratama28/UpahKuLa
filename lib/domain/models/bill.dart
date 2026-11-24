class Bill {
  const Bill({
    this.id,
    required this.name,
    required this.amount,
    required this.dueDate,
    required this.monthlyRecurring,
    required this.paid,
    this.paidDate,
    this.reminderDays = 3,
  });

  final int? id;
  final String name;
  final int amount;
  final DateTime dueDate;
  final bool monthlyRecurring;
  final bool paid;
  final DateTime? paidDate;
  final int reminderDays;
}
