import '../../core/date/calendar.dart';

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

  Bill copyWith({
    int? id,
    String? name,
    int? amount,
    DateTime? dueDate,
    bool? monthlyRecurring,
    bool? paid,
    DateTime? paidDate,
    int? reminderDays,
  }) {
    return Bill(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      dueDate: dueDate ?? this.dueDate,
      monthlyRecurring: monthlyRecurring ?? this.monthlyRecurring,
      paid: paid ?? this.paid,
      paidDate: paidDate ?? this.paidDate,
      reminderDays: reminderDays ?? this.reminderDays,
    );
  }

  /// Prototype: salin tagihan ini untuk bulan berikutnya.
  Bill repeatNextMonth() {
    final next = resolvePaydayDate(
      dueDate.year,
      dueDate.month + 1,
      dueDate.day,
    );
    return Bill(
      name: name,
      amount: amount,
      dueDate: next,
      monthlyRecurring: monthlyRecurring,
      paid: false,
      reminderDays: reminderDays,
    );
  }
}
