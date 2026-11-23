import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/domain/calculators/runout_forecast.dart';

void main() {
  group('calculateRunoutForecast', () {
    test('menandai risiko saat rata-rata belanja melebihi batas', () {
      final result = calculateRunoutForecast(
        today: DateTime(2026, 11, 23),
        nextPayday: DateTime(2026, 11, 28),
        remainingBudget: 384000,
        dailyLimit: 74073,
        recentSpending: const [96000, 96000, 96000],
      );

      expect(result.averageDailySpend, 96000);
      expect(result.estimatedRunout, DateTime(2026, 11, 27));
      expect(result.daysBeforePayday, 1);
      expect(result.atRisk, isTrue);
    });

    test('tidak berisiko saat anggaran cukup sampai gajian', () {
      final result = calculateRunoutForecast(
        today: DateTime(2026, 11, 23),
        nextPayday: DateTime(2026, 11, 28),
        remainingBudget: 1000000,
        dailyLimit: 74073,
        recentSpending: const [50000, 40000, 30000],
      );

      expect(result.atRisk, isFalse);
      expect(result.estimatedRunout, isNull);
    });

    test('anggaran nol langsung dianggap habis hari ini', () {
      final result = calculateRunoutForecast(
        today: DateTime(2026, 11, 23),
        nextPayday: DateTime(2026, 11, 28),
        remainingBudget: 0,
        dailyLimit: 74073,
        recentSpending: const [10000],
      );

      expect(result.atRisk, isTrue);
      expect(result.estimatedRunout, DateTime(2026, 11, 23));
      expect(result.daysBeforePayday, 5);
    });

    test('tanpa riwayat belanja tidak dianggap berisiko', () {
      final result = calculateRunoutForecast(
        today: DateTime(2026, 11, 23),
        nextPayday: DateTime(2026, 11, 28),
        remainingBudget: 500000,
        dailyLimit: 74073,
        recentSpending: const [],
      );

      expect(result.atRisk, isFalse);
      expect(result.averageDailySpend, 0);
    });
  });
}
