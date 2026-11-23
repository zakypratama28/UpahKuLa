import '../../core/date/calendar.dart';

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
}

/// Siklus gaji bulanan yang sedang berjalan.
///
/// Jika hari ini tanggal gajian, siklus baru dimulai hari ini dan dibagi
/// untuk hari-hari sampai gajian bulan berikutnya.
PayCycle currentPayCycle(DateTime today, int payday) {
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
