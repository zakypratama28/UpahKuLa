import '../models/pay_profile.dart';

/// Builder: menyusun profil gaji langkah demi langkah sebelum dipakai.
class UserProfileBuilder {
  UserProfileBuilder({required this.salary});

  final int salary;
  int _payday = 1;
  PayPattern _pattern = PayPattern.monthly;
  int _secondPayday = 15;
  int _savingsPercent = 10;

  UserProfileBuilder payday(int value) {
    _payday = value;
    return this;
  }

  UserProfileBuilder pattern(PayPattern value) {
    _pattern = value;
    return this;
  }

  UserProfileBuilder secondPayday(int value) {
    _secondPayday = value;
    return this;
  }

  UserProfileBuilder savingsPercent(int value) {
    _savingsPercent = value;
    return this;
  }

  PayProfile build() {
    return PayProfile(
      salary: salary,
      payday: _payday,
      pattern: _pattern,
      secondPayday: _secondPayday,
      savingsPercent: _savingsPercent,
    );
  }
}
