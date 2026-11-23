import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/params/app_params.dart';
import '../../../data/providers.dart';
import '../../../domain/calculators/budget_plan.dart';
import '../../../domain/calculators/safe_daily_amount.dart';
import '../../../domain/models/fixed_cost.dart';
import '../../../domain/models/pay_profile.dart';

class SetupState {
  const SetupState({
    this.salary = 0,
    this.payday = 0,
    this.kos = 0,
    this.kiriman = 0,
    this.cicilan = 0,
    this.savingsPercent = AppParams.defaultSavingsPercent,
    this.payPattern = 'monthly',
    this.dailyAmount = 0,
    this.daysRemaining = 0,
    this.savingsAmount = 0,
    this.remainingBudget = 0,
    this.showValidation = false,
    this.isSaving = false,
    this.saveError,
  });

  final int salary;
  final int payday;
  final int kos;
  final int kiriman;
  final int cicilan;
  final int savingsPercent;
  final String payPattern;
  final int dailyAmount;
  final int daysRemaining;
  final int savingsAmount;
  final int remainingBudget;
  final bool showValidation;
  final bool isSaving;
  final String? saveError;

  int get fixedCosts => kos + kiriman + cicilan;
  bool get isSalaryValid => salary > 0;
  bool get isPaydayValid => payday >= 1 && payday <= 31;
  bool get canSubmit => isSalaryValid && isPaydayValid && !isSaving;
  bool get isOverCommitted => isSalaryValid && remainingBudget <= 0;

  SetupState copyWith({
    int? salary,
    int? payday,
    int? kos,
    int? kiriman,
    int? cicilan,
    int? savingsPercent,
    String? payPattern,
    int? dailyAmount,
    int? daysRemaining,
    int? savingsAmount,
    int? remainingBudget,
    bool? showValidation,
    bool? isSaving,
    String? saveError,
    bool clearSaveError = false,
  }) {
    return SetupState(
      salary: salary ?? this.salary,
      payday: payday ?? this.payday,
      kos: kos ?? this.kos,
      kiriman: kiriman ?? this.kiriman,
      cicilan: cicilan ?? this.cicilan,
      savingsPercent: savingsPercent ?? this.savingsPercent,
      payPattern: payPattern ?? this.payPattern,
      dailyAmount: dailyAmount ?? this.dailyAmount,
      daysRemaining: daysRemaining ?? this.daysRemaining,
      savingsAmount: savingsAmount ?? this.savingsAmount,
      remainingBudget: remainingBudget ?? this.remainingBudget,
      showValidation: showValidation ?? this.showValidation,
      isSaving: isSaving ?? this.isSaving,
      saveError: clearSaveError ? null : (saveError ?? this.saveError),
    );
  }
}

final setupViewModelProvider = NotifierProvider<SetupViewModel, SetupState>(
  SetupViewModel.new,
  isAutoDispose: true,
);

class SetupViewModel extends Notifier<SetupState> {
  @override
  SetupState build() {
    return _recalculate(const SetupState());
  }

  SetupState _recalculate(SetupState next) {
    if (!next.isSalaryValid) {
      return next.copyWith(
        dailyAmount: 0,
        daysRemaining: 0,
        savingsAmount: 0,
        remainingBudget: 0,
      );
    }
    final budget = calculateBudgetPlan(
      salary: next.salary,
      fixedCosts: next.fixedCosts,
      savingsPercent: next.savingsPercent,
    );
    if (!next.isPaydayValid) {
      return next.copyWith(
        dailyAmount: 0,
        daysRemaining: 0,
        savingsAmount: budget.savings,
        remainingBudget: budget.remaining,
      );
    }
    final safe = calculateSafeDailyAmount(
      salary: next.salary,
      fixedCosts: next.fixedCosts,
      savingsPercent: next.savingsPercent,
      payday: next.payday,
      today: ref.read(nowProvider)(),
    );
    return next.copyWith(
      dailyAmount: safe.dailyLimit,
      daysRemaining: safe.cycle.daysRemaining,
      savingsAmount: budget.savings,
      remainingBudget: budget.remaining,
    );
  }

  void updateSalary(int value) {
    state = _recalculate(state.copyWith(salary: value));
  }

  void updatePayday(int value) {
    state = _recalculate(state.copyWith(payday: value));
  }

  void updateKos(int value) {
    state = _recalculate(state.copyWith(kos: value));
  }

  void updateKiriman(int value) {
    state = _recalculate(state.copyWith(kiriman: value));
  }

  void updateCicilan(int value) {
    state = _recalculate(state.copyWith(cicilan: value));
  }

  void updateSavingsPercent(int value) {
    state = _recalculate(state.copyWith(savingsPercent: value));
  }

  void updatePayPattern(String value) {
    state = _recalculate(state.copyWith(payPattern: value));
  }

  Future<bool> save() async {
    if (!state.canSubmit) {
      state = state.copyWith(showValidation: true);
      return false;
    }
    state = state.copyWith(isSaving: true, clearSaveError: true);
    try {
      final repository = ref.read(settingsRepositoryProvider);
      await repository.savePayProfile(
        PayProfile(
          salary: state.salary,
          payday: state.payday,
          savingsPercent: state.savingsPercent,
        ),
      );
      await repository.saveFixedCosts([
        if (state.kos > 0)
          FixedCost(name: 'Kos', type: FixedCostTypes.kos, amount: state.kos),
        if (state.kiriman > 0)
          FixedCost(
            name: 'Kiriman keluarga',
            type: FixedCostTypes.kiriman,
            amount: state.kiriman,
          ),
        if (state.cicilan > 0)
          FixedCost(
            name: 'Cicilan',
            type: FixedCostTypes.cicilan,
            amount: state.cicilan,
          ),
      ]);

      ref.invalidate(payProfileProvider);
      ref.invalidate(currentCycleProvider);
      ref.invalidate(fixedCostsProvider);
      ref.invalidate(cycleExpensesProvider);
      state = state.copyWith(isSaving: false);
      return true;
    } on Object {
      state = state.copyWith(
        isSaving: false,
        saveError: 'Data belum tersimpan. Coba lagi.',
      );
      return false;
    }
  }
}
