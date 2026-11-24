import 'package:flutter_riverpod/flutter_riverpod.dart';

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

final loanFormProvider = NotifierProvider<LoanFormViewModel, LoanFormState>(
  LoanFormViewModel.new,
);

class LoanFormViewModel extends Notifier<LoanFormState> {
  @override
  LoanFormState build() => const LoanFormState();

  void updatePrincipal(int value) {
    state = state.copyWith(principal: value, showValidation: false);
  }

  void updateTotalRepayment(int value) {
    state = state.copyWith(totalRepayment: value, showValidation: false);
  }

  void updateTenor(int value) {
    state = state.copyWith(tenorDays: value, showValidation: false);
  }

  void validate() {
    state = state.copyWith(showValidation: true);
  }
}
