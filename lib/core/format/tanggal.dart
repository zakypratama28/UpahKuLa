const List<String> _namaBulanSingkat = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

String namaBulanSingkat(int bulan) {
  if (bulan < 1 || bulan > 12) return '';
  return _namaBulanSingkat[bulan - 1];
}

/// Contoh: `25 Nov - 24 Des`.
String formatRentangSiklus(DateTime mulai, DateTime selesai) {
  return '${mulai.day} ${namaBulanSingkat(mulai.month)} - '
      '${selesai.day} ${namaBulanSingkat(selesai.month)}';
}

String formatTanggalSingkat(DateTime tanggal) {
  return '${tanggal.day} ${namaBulanSingkat(tanggal.month)} ${tanggal.year}';
}

String formatTanggalBulan(DateTime tanggal) {
  return '${tanggal.day} ${namaBulanSingkat(tanggal.month)}';
}

String formatJam(DateTime waktu) {
  final jam = waktu.hour.toString().padLeft(2, '0');
  final menit = waktu.minute.toString().padLeft(2, '0');
  return '$jam.$menit';
}

String formatTanggalJam(DateTime waktu) {
  return '${waktu.day} ${namaBulanSingkat(waktu.month)}, ${formatJam(waktu)}';
}
