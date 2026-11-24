import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/core/format/tanggal.dart';

void main() {
  test('format tanggal panjang berbahasa Indonesia', () {
    final date = DateTime(2026, 11, 21);

    expect(formatTanggalPanjang(date), 'Sabtu, 21 November');
    expect(formatHariTanggalSingkat(date), 'Sabtu, 21 Nov');
    expect(formatBulanTahun(date), 'November 2026');
  });

  test('nama hari mengikuti urutan Senin sampai Minggu', () {
    expect(namaHari(DateTime(2026, 11, 23)), 'Senin');
    expect(namaHari(DateTime(2026, 11, 29)), 'Minggu');
  });

  test('format tanggal pendek tetap memuat tahun', () {
    expect(formatTanggalSingkat(DateTime(2026, 1, 5)), '5 Jan 2026');
    expect(formatTanggalBulan(DateTime(2026, 1, 5)), '5 Jan');
  });
}
