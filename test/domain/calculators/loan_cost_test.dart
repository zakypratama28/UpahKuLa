import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/domain/calculators/loan_cost.dart';

void main() {
  test('menghitung biaya pinjaman sesuai contoh desain', () {
    final cost = calculateLoanCost(
      principal: 1000000,
      totalRepayment: 1300000,
      tenorDays: 14,
      safeDailyAmount: 74073,
    );

    expect(cost, isNotNull);
    final value = cost!;
    expect(value.totalCost, 300000);
    expect(value.costPercent, closeTo(30, 0.001));
    expect(value.annualSimplePercent, closeTo(782.1428, 0.001));
    expect(value.safeDays, closeTo(17.55, 0.01));
    expect(value.hasSafeDays, isTrue);
  });

  test('sembunyikan hari uang aman bila batas harian nol', () {
    final cost = calculateLoanCost(
      principal: 1000000,
      totalRepayment: 1300000,
      tenorDays: 14,
      safeDailyAmount: 0,
    );

    expect(cost, isNotNull);
    final value = cost!;
    expect(value.hasSafeDays, isFalse);
    expect(value.safeDays, 0);
  });

  test('pinjaman tanpa biaya tetap valid', () {
    final cost = calculateLoanCost(
      principal: 500000,
      totalRepayment: 500000,
      tenorDays: 30,
      safeDailyAmount: 100000,
    );

    expect(cost, isNotNull);
    final value = cost!;
    expect(value.totalCost, 0);
    expect(value.costPercent, 0);
    expect(value.annualSimplePercent, 0);
  });

  test('menolak input yang tidak masuk akal', () {
    expect(
      calculateLoanCost(
        principal: 0,
        totalRepayment: 1000000,
        tenorDays: 14,
        safeDailyAmount: 74073,
      ),
      isNull,
    );
    expect(
      calculateLoanCost(
        principal: 1000000,
        totalRepayment: 900000,
        tenorDays: 14,
        safeDailyAmount: 74073,
      ),
      isNull,
    );
    expect(
      calculateLoanCost(
        principal: 1000000,
        totalRepayment: 1300000,
        tenorDays: 0,
        safeDailyAmount: 74073,
      ),
      isNull,
    );
  });
}
