import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/domain/calculators/pay_cycle.dart';
import 'package:upahku/domain/models/pay_profile.dart';

void main() {
  group('PayCycle.forPattern', () {
    test('bulanan memakai tanggal gajian yang sama', () {
      final cycle = PayCycle.forPattern(
        pattern: PayPattern.monthly,
        today: DateTime(2026, 11, 20),
        payday: 25,
      );

      expect(cycle.start, DateTime(2026, 10, 25));
      expect(cycle.nextPayday, DateTime(2026, 11, 25));
      expect(cycle.daysRemaining, 5);
    });

    test('dua kali sebulan memakai tanggal terdekat', () {
      final cycle = PayCycle.forPattern(
        pattern: PayPattern.twiceMonthly,
        today: DateTime(2026, 11, 20),
        payday: 25,
        secondPayday: 10,
      );

      expect(cycle.start, DateTime(2026, 11, 10));
      expect(cycle.nextPayday, DateTime(2026, 11, 25));
      expect(cycle.daysRemaining, 5);
    });

    test('mingguan menghitung dari hari gajian terakhir', () {
      final cycle = PayCycle.forPattern(
        pattern: PayPattern.weekly,
        today: DateTime(2026, 11, 26),
        payday: DateTime.monday,
      );

      expect(cycle.start, DateTime(2026, 11, 23));
      expect(cycle.nextPayday, DateTime(2026, 11, 30));
      expect(cycle.daysRemaining, 4);
    });
  });
}
