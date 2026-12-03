import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/date/calendar.dart';
import '../../../data/repositories/expense_repository.dart';
import '../../../domain/calculators/pay_cycle.dart';
import '../../../domain/calculators/runout_forecast.dart';
import '../../../domain/calculators/safe_daily_amount.dart';
import '../../../domain/calculators/seven_day_spending.dart';
import '../../../domain/models/expense.dart';
import '../../../domain/models/pay_profile.dart';
import '../../profile/viewmodel/profile_viewmodel.dart';

class HomeState {
  const HomeState({
    required this.profile,
    required this.cycle,
    required this.plan,
    required this.todayExpenses,
    required this.fixedCostsTotal,
    required this.sevenDaySpending,
    required this.forecast,
  });

  final PayProfile profile;
  final PayCycle cycle;
  final SafeDailyAmount plan;
  final List<Expense> todayExpenses;
  final int fixedCostsTotal;
  final List<DailySpending> sevenDaySpending;
  final RunoutForecast forecast;

  int get remainingThisMonth => plan.dailyLimit * cycle.daysRemaining;
}

class HomeViewModel extends ChangeNotifier {
  HomeViewModel(this._profile, this._expenses, this._now) {
    _profile.addListener(_onProfileChanged);
    _subscription = _expenses.watchAllExpenses().listen(
      _onExpenses,
      onError: _onError,
    );
  }

  final ProfileViewModel _profile;
  final ExpenseRepository _expenses;
  final DateTime Function() _now;
  StreamSubscription<List<Expense>>? _subscription;

  List<Expense> _allExpenses = const [];
  HomeState? _state;
  bool _isLoading = true;
  String? _error;

  HomeState? get state => _state;
  bool get isLoading => _isLoading;
  String? get error => _error;
  DateTime get currentDate => _now();

  void refresh() => _recompute();

  void _onExpenses(List<Expense> items) {
    _allExpenses = items;
    _isLoading = false;
    _recompute();
  }

  void _onError(Object error, StackTrace stackTrace) {
    _isLoading = false;
    _error = 'Uang aman belum bisa dihitung.';
    notifyListeners();
  }

  void _onProfileChanged() => _recompute();

  void _recompute() {
    final profile = _profile.payProfile;
    if (profile == null) {
      _state = null;
      _isLoading = false;
      _error = 'Profil gaji belum diatur.';
      notifyListeners();
      return;
    }

    final now = _now();
    final today = dateOnly(now);
    final cycle = PayCycle.forPattern(
      pattern: profile.pattern,
      today: now,
      payday: profile.payday,
      secondPayday: profile.secondPayday,
    );
    final cycleStart = cycle.start;
    final todayExpenses =
        _allExpenses
            .where((expense) => toDateKey(expense.date) == toDateKey(today))
            .toList(growable: false)
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final spentToday = todayExpenses.fold<int>(
      0,
      (total, expense) => total + expense.amount,
    );
    final spentBeforeToday = _allExpenses
        .where((expense) {
          final date = dateOnly(expense.date);
          return !date.isBefore(cycleStart) && date.isBefore(today);
        })
        .fold<int>(0, (total, expense) => total + expense.amount);
    final fixedTotal = _profile.fixedCosts.fold<int>(
      0,
      (total, cost) => total + cost.amount,
    );
    final plan = calculateSafeDailyAmount(
      salary: profile.salary,
      fixedCosts: fixedTotal,
      savingsPercent: profile.savingsPercent,
      payday: profile.payday,
      pattern: profile.pattern,
      secondPayday: profile.secondPayday,
      today: now,
      spentBeforeToday: spentBeforeToday,
      spentToday: spentToday,
    );
    final sevenDay = calculateSevenDaySpending(_allExpenses, now);
    final remainingAfterToday = plan.remainingBudget - plan.spentToday;
    final forecast = calculateRunoutForecast(
      today: today,
      nextPayday: cycle.nextPayday,
      remainingBudget: remainingAfterToday < 0 ? 0 : remainingAfterToday,
      dailyLimit: plan.dailyLimit,
      recentSpending: sevenDay.map((day) => day.amount).toList(growable: false),
    );

    _state = HomeState(
      profile: profile,
      cycle: cycle,
      plan: plan,
      todayExpenses: todayExpenses,
      fixedCostsTotal: fixedTotal,
      sevenDaySpending: sevenDay,
      forecast: forecast,
    );
    _isLoading = false;
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _profile.removeListener(_onProfileChanged);
    _subscription?.cancel();
    super.dispose();
  }
}
