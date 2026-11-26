import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/domain/builders/expense_builder.dart';
import 'package:upahku/domain/builders/user_profile_builder.dart';
import 'package:upahku/domain/models/bill.dart';
import 'package:upahku/domain/models/pay_profile.dart';

void main() {
  test('ExpenseBuilder menyusun catatan lengkap', () {
    final expense = ExpenseBuilder(amount: 18000)
        .category('Makan')
        .note('  Makan siang  ')
        .date(DateTime(2026, 11, 26, 13))
        .createdAt(DateTime(2026, 11, 26, 13, 10))
        .build();

    expect(expense.amount, 18000);
    expect(expense.category, 'Makan');
    expect(expense.note, 'Makan siang');
    expect(expense.date, DateTime(2026, 11, 26));
  });

  test('ExpenseBuilder menolak data belum lengkap', () {
    expect(() => ExpenseBuilder(amount: 0).build(), throwsArgumentError);
    expect(
      () => ExpenseBuilder(amount: 1000).build(),
      throwsA(isA<StateError>()),
    );
  });

  test('UserProfileBuilder menyimpan pola gajian', () {
    final profile = UserProfileBuilder(salary: 5357982)
        .payday(25)
        .pattern(PayPattern.twiceMonthly)
        .secondPayday(10)
        .savingsPercent(10)
        .build();

    expect(profile.salary, 5357982);
    expect(profile.pattern, PayPattern.twiceMonthly);
    expect(profile.secondPayday, 10);
  });

  test('Bill.repeatNextMonth menyalin tagihan tanpa status lunas', () {
    final bill = Bill(
      id: 7,
      name: 'Kos',
      amount: 1800000,
      dueDate: DateTime(2026, 11, 30),
      monthlyRecurring: true,
      paid: true,
      paidDate: DateTime(2026, 11, 30),
      reminderDays: 1,
    );

    final next = bill.repeatNextMonth();

    expect(next.id, isNull);
    expect(next.name, 'Kos');
    expect(next.dueDate, DateTime(2026, 12, 30));
    expect(next.paid, isFalse);
    expect(next.paidDate, isNull);
    expect(next.reminderDays, 1);
  });
}
