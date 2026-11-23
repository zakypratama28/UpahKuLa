/// Utilitas tanggal kalender lokal, tanpa ketergantungan Flutter.
DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime addDays(DateTime value, int days) {
  final date = dateOnly(value);
  return DateTime(date.year, date.month, date.day + days);
}

int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

/// Tanggal gajian 29-31 mengikuti hari terakhir bulan yang lebih pendek.
DateTime resolvePaydayDate(int year, int month, int payday) {
  final lastDay = daysInMonth(year, month);
  final day = payday.clamp(1, lastDay);
  return DateTime(year, month, day);
}

/// Kunci kalender lokal `yyyyMMdd`, aman dari pergeseran zona waktu.
int toDateKey(DateTime value) {
  final date = dateOnly(value);
  return date.year * 10000 + date.month * 100 + date.day;
}

DateTime fromDateKey(int key) {
  final year = key ~/ 10000;
  final month = (key % 10000) ~/ 100;
  final day = key % 100;
  return DateTime(year, month, day);
}
