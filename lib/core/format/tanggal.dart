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

const List<String> _namaBulanPanjang = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

const List<String> _namaHari = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];

String namaBulanSingkat(int bulan) {
  if (bulan < 1 || bulan > 12) return '';
  return _namaBulanSingkat[bulan - 1];
}

String namaBulanPanjang(int bulan) {
  if (bulan < 1 || bulan > 12) return '';
  return _namaBulanPanjang[bulan - 1];
}

String namaHari(DateTime tanggal) {
  return _namaHari[tanggal.weekday - 1];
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

/// Contoh: `Sabtu, 21 November`.
String formatTanggalPanjang(DateTime tanggal) {
  return '${namaHari(tanggal)}, ${tanggal.day} '
      '${namaBulanPanjang(tanggal.month)}';
}

/// Contoh: `Sabtu, 21 Nov`.
String formatHariTanggalSingkat(DateTime tanggal) {
  return '${namaHari(tanggal)}, ${tanggal.day} '
      '${namaBulanSingkat(tanggal.month)}';
}

/// Contoh: `November 2026`.
String formatBulanTahun(DateTime tanggal) {
  return '${namaBulanPanjang(tanggal.month)} ${tanggal.year}';
}

String formatJam(DateTime waktu) {
  final jam = waktu.hour.toString().padLeft(2, '0');
  final menit = waktu.minute.toString().padLeft(2, '0');
  return '$jam.$menit';
}

String formatTanggalJam(DateTime waktu) {
  return '${waktu.day} ${namaBulanSingkat(waktu.month)}, ${formatJam(waktu)}';
}
