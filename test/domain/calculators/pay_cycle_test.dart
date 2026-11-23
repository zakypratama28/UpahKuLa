import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/core/date/calendar.dart';
import 'package:upahku/domain/calculators/pay_cycle.dart';

void main() {
  group('currentPayCycle', () {
    test('memakai siklus berjalan sebelum tanggal gajian', () {
      final cycle = currentPayCycle(DateTime(2026, 11, 23), 25);

      expect(cycle.start, DateTime(2026, 10, 25));
      expect(cycle.endInclusive, DateTime(2026, 11, 24));
      expect(cycle.nextPayday, DateTime(2026, 11, 25));
      expect(cycle.daysRemaining, 2);
    });

    test('hari gajian memulai siklus baru tanpa pembagian nol', () {
      final cycle = currentPayCycle(DateTime(2026, 11, 25), 25);

      expect(cycle.start, DateTime(2026, 11, 25));
      expect(cycle.endInclusive, DateTime(2026, 12, 24));
      expect(cycle.nextPayday, DateTime(2026, 12, 25));
      expect(cycle.daysRemaining, 30);
      expect(cycle.daysRemaining, greaterThan(0));
    });

    test('tanggal gajian 31 mengikuti hari terakhir Februari', () {
      final cycle = currentPayCycle(DateTime(2026, 2, 10), 31);

      expect(cycle.start, DateTime(2026, 1, 31));
      expect(cycle.nextPayday, DateTime(2026, 2, 28));
      expect(cycle.endInclusive, DateTime(2026, 2, 27));
      expect(cycle.daysRemaining, 18);
    });
  });

  group('resolvePaydayDate', () {
    test('membatasi tanggal 31 ke akhir bulan pendek', () {
      expect(resolvePaydayDate(2026, 2, 31), DateTime(2026, 2, 28));
      expect(resolvePaydayDate(2026, 4, 31), DateTime(2026, 4, 30));
      expect(resolvePaydayDate(2026, 12, 31), DateTime(2026, 12, 31));
    });
  });

  group('kunci tanggal kalender', () {
    test('bolak-balik tanpa pergeseran zona waktu', () {
      final date = DateTime(2026, 11, 23);
      final key = toDateKey(date);

      expect(key, 20261123);
      expect(fromDateKey(key), date);
    });
  });
}
