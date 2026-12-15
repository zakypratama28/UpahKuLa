import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/params/app_params.dart';
import '../../../core/session/session_manager.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../domain/builders/user_profile_builder.dart';
import '../../../domain/calculators/budget_plan.dart';
import '../../../domain/calculators/safe_daily_amount.dart';
import '../../../domain/models/fixed_cost.dart';
import '../../../domain/models/pay_profile.dart';
import '../../../domain/models/user.dart';

class SetupState {
  const SetupState({
    this.salary = 0,
    this.payday = 0,
    this.secondPayday = 15,
    this.pattern = PayPattern.monthly,
    this.fixedCosts = _defaultFixedCosts,
    this.savingsPercent = AppParams.defaultSavingsPercent,
    this.dailyAmount = 0,
    this.daysRemaining = 0,
    this.savingsAmount = 0,
    this.remainingBudget = 0,
    this.showValidation = false,
    this.isSaving = false,
    this.saveError,
  });

  static const _defaultFixedCosts = <FixedCost>[
    FixedCost(name: 'Kos', type: FixedCostTypes.kos, amount: 0),
    FixedCost(
      name: 'Kirim ke keluarga',
      type: FixedCostTypes.kiriman,
      amount: 0,
    ),
    FixedCost(name: 'Cicilan', type: FixedCostTypes.cicilan, amount: 0),
  ];

  final int salary;
  final int payday;
  final int secondPayday;
  final PayPattern pattern;
  final List<FixedCost> fixedCosts;
  final int savingsPercent;
  final int dailyAmount;
  final int daysRemaining;
  final int savingsAmount;
  final int remainingBudget;
  final bool showValidation;
  final bool isSaving;
  final String? saveError;

  int get fixedCostsTotal => fixedCosts.fold<int>(
    0,
    (total, cost) => total + (cost.amount > 0 ? cost.amount : 0),
  );
  bool get isSalaryValid => salary > 0;
  bool get isPaydayValid => switch (pattern) {
    PayPattern.weekly => payday >= 1 && payday <= 7,
    PayPattern.twiceMonthly =>
      payday >= 1 && payday <= 31 && secondPayday >= 1 && secondPayday <= 31,
    PayPattern.monthly => payday >= 1 && payday <= 31,
  };
  bool get canSubmit => isSalaryValid && isPaydayValid && !isSaving;
  bool get isOverCommitted => isSalaryValid && remainingBudget <= 0;

  SetupState copyWith({
    int? salary,
    int? payday,
    int? secondPayday,
    PayPattern? pattern,
    List<FixedCost>? fixedCosts,
    int? savingsPercent,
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
      secondPayday: secondPayday ?? this.secondPayday,
      pattern: pattern ?? this.pattern,
      fixedCosts: fixedCosts ?? this.fixedCosts,
      savingsPercent: savingsPercent ?? this.savingsPercent,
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

class SetupViewModel extends ChangeNotifier {
  SetupViewModel(this._settings, this._now) {
    _state = _recalculate(const SetupState());
    _sessionSub = SessionManager.instance.changes.listen((_) => reset());
  }

  final SettingsRepository _settings;
  final DateTime Function() _now;
  late SetupState _state;
  StreamSubscription<User?>? _sessionSub;

  SetupState get state => _state;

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
      fixedCosts: next.fixedCostsTotal,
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
      fixedCosts: next.fixedCostsTotal,
      savingsPercent: next.savingsPercent,
      payday: next.payday,
      pattern: next.pattern,
      secondPayday: next.secondPayday,
      today: _now(),
    );
    return next.copyWith(
      dailyAmount: safe.dailyLimit,
      daysRemaining: safe.cycle.daysRemaining,
      savingsAmount: budget.savings,
      remainingBudget: budget.remaining,
    );
  }

  void _set(SetupState next) {
    _state = _recalculate(next);
    notifyListeners();
  }

  void reset() {
    _state = _recalculate(const SetupState());
    notifyListeners();
  }

  void loadFromProfile(PayProfile profile, List<FixedCost> costs) {
    _set(
      _state.copyWith(
        salary: profile.salary,
        payday: profile.payday,
        secondPayday: profile.secondPayday,
        pattern: profile.pattern,
        savingsPercent: profile.savingsPercent,
        fixedCosts: List.unmodifiable(costs),
        clearSaveError: true,
      ),
    );
  }

  void updateSalary(int value) {
    _set(_state.copyWith(salary: value, clearSaveError: true));
  }

  void updatePayday(int value) {
    _set(_state.copyWith(payday: value, clearSaveError: true));
  }

  void updateSecondPayday(int value) {
    _set(_state.copyWith(secondPayday: value, clearSaveError: true));
  }

  void updatePattern(PayPattern value) {
    final payday = switch (value) {
      PayPattern.weekly => _state.payday.clamp(1, 7),
      _ => _state.payday <= 31 ? _state.payday : 30,
    };
    _set(_state.copyWith(pattern: value, payday: payday, clearSaveError: true));
  }

  void upsertFixedCost({int? index, required FixedCost cost}) {
    final next = List<FixedCost>.of(_state.fixedCosts);
    if (index == null || index < 0 || index >= next.length) {
      next.add(cost);
    } else {
      next[index] = cost;
    }
    _set(
      _state.copyWith(
        fixedCosts: List.unmodifiable(next),
        clearSaveError: true,
      ),
    );
  }

  void removeFixedCost(int index) {
    if (index < 0 || index >= _state.fixedCosts.length) return;
    final next = List<FixedCost>.of(_state.fixedCosts)..removeAt(index);
    _set(
      _state.copyWith(
        fixedCosts: List.unmodifiable(next),
        clearSaveError: true,
      ),
    );
  }

  void replaceFixedCosts(List<FixedCost> costs) {
    _set(
      _state.copyWith(
        fixedCosts: List.unmodifiable(costs),
        clearSaveError: true,
      ),
    );
  }

  void updateSavingsPercent(int value) {
    _set(_state.copyWith(savingsPercent: value, clearSaveError: true));
  }

  Future<bool> save() async {
    if (!_state.canSubmit) {
      _set(_state.copyWith(showValidation: true));
      return false;
    }
    _set(_state.copyWith(isSaving: true, clearSaveError: true));
    try {
      await _settings.savePayProfile(
        UserProfileBuilder(salary: _state.salary)
            .payday(_state.payday)
            .pattern(_state.pattern)
            .secondPayday(_state.secondPayday)
            .savingsPercent(_state.savingsPercent)
            .build(),
      );
      await _settings.saveFixedCosts(
        _state.fixedCosts
            .where((cost) => cost.amount > 0)
            .toList(growable: false),
      );
      _state = _state.copyWith(isSaving: false);
      notifyListeners();
      return true;
    } on Object {
      _set(
        _state.copyWith(
          isSaving: false,
          saveError: 'Data belum tersimpan. Coba lagi.',
        ),
      );
      return false;
    }
  }

  @override
  void dispose() {
    _sessionSub?.cancel();
    super.dispose();
  }
}
