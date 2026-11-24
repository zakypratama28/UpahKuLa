import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/core/format/persen.dart';

void main() {
  test('format persen memakai koma dan pembulatan desimal', () {
    expect(formatPersen(30), '30%');
    expect(formatPersen(782.1428), '782%');
    expect(formatAngkaDesimal(17.55, desimal: 1), '17,6');
  });

  test('format angka ribuan tetap aman untuk nilai besar', () {
    expect(formatAngkaDesimal(1234.5, desimal: 1), '1.234,5');
  });
}
