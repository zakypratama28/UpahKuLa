import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/core/format/rupiah.dart';

void main() {
  group('formatRupiah', () {
    test('memakai pemisah ribuan tanpa desimal', () {
      expect(formatRupiah(74073), 'Rp74.073');
      expect(formatRupiah(5357982), 'Rp5.357.982');
      expect(formatRupiah(0), 'Rp0');
    });

    test('menulis nominal negatif dengan tanda minus di depan', () {
      expect(formatRupiah(-18000), '-Rp18.000');
    });
  });

  group('parseRupiah', () {
    test('membaca isian dengan titik dan awalan Rp', () {
      expect(parseRupiah('Rp 5.357.982'), 5357982);
      expect(parseRupiah('74.073'), 74073);
    });

    test('isian kosong menjadi nol', () {
      expect(parseRupiah(''), 0);
      expect(parseRupiah('Rp '), 0);
    });
  });
}
