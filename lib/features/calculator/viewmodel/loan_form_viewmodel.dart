import 'package:flutter/foundation.dart';

import '../../../domain/calculators/loan_cost.dart';

class LoanFormState {
  const LoanFormState({
    this.principal = 0,
    this.totalRepayment = 0,
    this.tenorDays = 0,
    this.showValidation = false,
  });

  final int principal;
  final int totalRepayment;
  final int tenorDays;
  final bool showValidation;

  LoanCost? result(int safeDailyAmount) {
    return calculateLoanCost(
      principal: principal,
      totalRepayment: totalRepayment,
      tenorDays: tenorDays,
      safeDailyAmount: safeDailyAmount,
    );
  }

  LoanFormState copyWith({
    int? principal,
    int? totalRepayment,
    int? tenorDays,
    bool? showValidation,
  }) {
    return LoanFormState(
      principal: principal ?? this.principal,
      totalRepayment: totalRepayment ?? this.totalRepayment,
      tenorDays: tenorDays ?? this.tenorDays,
      showValidation: showValidation ?? this.showValidation,
    );
  }
}

class LoanCalcViewModel extends ChangeNotifier {
  LoanFormState _state = const LoanFormState();
  LoanFormState get state => _state;

  void updatePrincipal(int value) {
    _state = _state.copyWith(principal: value, showValidation: false);
    notifyListeners();
  }

  void updateTotalRepayment(int value) {
    _state = _state.copyWith(totalRepayment: value, showValidation: false);
    notifyListeners();
  }

  void updateTenor(int value) {
    _state = _state.copyWith(tenorDays: value, showValidation: false);
    notifyListeners();
  }

  void validate() {
    _state = _state.copyWith(showValidation: true);
    notifyListeners();
  }
}
