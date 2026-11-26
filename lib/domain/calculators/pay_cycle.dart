import '../../core/date/calendar.dart';
import '../models/pay_profile.dart';

class PayCycle {
  const PayCycle({
    required this.start,
    required this.endInclusive,
    required this.nextPayday,
    required this.daysRemaining,
  });

  final DateTime start;
  final DateTime endInclusive;
  final DateTime nextPayday;

  /// Jumlah hari dari hari ini sampai gajian berikutnya.
  /// Pada hari gajian nilainya adalah panjang siklus penuh, bukan nol.
  final int daysRemaining;

  /// Factory Method: satu pintu untuk semua pola gajian.
  factory PayCycle.forPattern({
    required PayPattern pattern,
    required DateTime today,
    required int payday,
    int secondPayday = 15,
  }) {
    return switch (pattern) {
      PayPattern.monthly => monthlyCycle(today, payday),
      PayPattern.twiceMonthly => twiceMonthlyCycle(today, payday, secondPayday),
      PayPattern.weekly => weeklyCycle(today, payday),
    };
  }
}

/// Siklus gaji bulanan yang sedang berjalan.
///
/// Jika hari ini tanggal gajian, siklus baru dimulai hari ini dan dibagi
/// untuk hari-hari sampai gajian bulan berikutnya.
PayCycle currentPayCycle(DateTime today, int payday) {
  return monthlyCycle(today, payday);
}

PayCycle monthlyCycle(DateTime today, int payday) {
  final date = dateOnly(today);
  final clampedPayday = payday.clamp(1, 31);
  final thisMonth = resolvePaydayDate(date.year, date.month, clampedPayday);

  late final DateTime start;
  late final DateTime nextPayday;
  if (date.isBefore(thisMonth)) {
    start = resolvePaydayDate(date.year, date.month - 1, clampedPayday);
    nextPayday = thisMonth;
  } else {
    start = thisMonth;
    nextPayday = resolvePaydayDate(date.year, date.month + 1, clampedPayday);
  }

  return PayCycle(
    start: start,
    endInclusive: addDays(nextPayday, -1),
    nextPayday: nextPayday,
    daysRemaining: nextPayday.difference(date).inDays,
  );
}

PayCycle twiceMonthlyCycle(DateTime today, int first, int second) {
  final date = dateOnly(today);
  final a = first.clamp(1, 31);
  final b = second.clamp(1, 31);
  final dates = <DateTime>[
    for (var offset = -1; offset <= 1; offset++)
      resolvePaydayDate(date.year, date.month + offset, a),
    for (var offset = -1; offset <= 1; offset++)
      resolvePaydayDate(date.year, date.month + offset, b),
  ]..sort();
  final start = dates.lastWhere(
    (item) => !item.isAfter(date),
    orElse: () => dates.first,
  );
  final next = dates.firstWhere(
    (item) => item.isAfter(date),
    orElse: () => addDays(dates.last, 31),
  );
  return PayCycle(
    start: start,
    endInclusive: addDays(next, -1),
    nextPayday: next,
    daysRemaining: next.difference(date).inDays,
  );
}

PayCycle weeklyCycle(DateTime today, int weekday) {
  final date = dateOnly(today);
  final target = weekday.clamp(1, 7);
  final start = addDays(date, -((date.weekday - target) % 7));
  final next = addDays(start, 7);
  return PayCycle(
    start: start,
    endInclusive: addDays(next, -1),
    nextPayday: next,
    daysRemaining: next.difference(date).inDays,
  );
}
