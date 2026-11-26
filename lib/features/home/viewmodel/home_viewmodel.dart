import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/date/calendar.dart';
import '../../../data/providers.dart';
import '../../../domain/calculators/pay_cycle.dart';
import '../../../domain/calculators/runout_forecast.dart';
import '../../../domain/calculators/safe_daily_amount.dart';
import '../../../domain/calculators/seven_day_spending.dart';
import '../../../domain/models/expense.dart';
import '../../../domain/models/pay_profile.dart';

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

final homeViewModelProvider = AsyncNotifierProvider<HomeViewModel, HomeState>(
  HomeViewModel.new,
);

class HomeViewModel extends AsyncNotifier<HomeState> {
  @override
  Future<HomeState> build() async {
    final profile = ref.watch(payProfileProvider);
    if (profile == null) {
      throw StateError('Profil gaji belum diatur');
    }

    final fixedCosts = await ref.watch(fixedCostsProvider.future);
    final expenses = await ref.watch(cycleExpensesProvider.future);
    final allExpenses = await ref.watch(allExpensesProvider.future);
    final now = ref.watch(nowProvider)();
    final cycle =
        ref.watch(currentCycleProvider) ??
        PayCycle.forPattern(
          pattern: profile.pattern,
          today: now,
          payday: profile.payday,
          secondPayday: profile.secondPayday,
        );
    final todayKey = toDateKey(now);
    final todayExpenses = expenses
        .where((expense) => toDateKey(expense.date) == todayKey)
        .toList(growable: false);
    final spentToday = todayExpenses.fold<int>(
      0,
      (total, expense) => total + expense.amount,
    );
    final spentBeforeToday = expenses
        .where((expense) => toDateKey(expense.date) < todayKey)
        .fold<int>(0, (total, expense) => total + expense.amount);
    final fixedTotal = fixedCosts.fold<int>(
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
    final sevenDay = calculateSevenDaySpending(allExpenses, now);
    final remainingAfterToday = plan.remainingBudget - plan.spentToday;
    final forecast = calculateRunoutForecast(
      today: dateOnly(now),
      nextPayday: cycle.nextPayday,
      remainingBudget: remainingAfterToday < 0 ? 0 : remainingAfterToday,
      dailyLimit: plan.dailyLimit,
      recentSpending: sevenDay.map((day) => day.amount).toList(growable: false),
    );

    return HomeState(
      profile: profile,
      cycle: cycle,
      plan: plan,
      todayExpenses: todayExpenses,
      fixedCostsTotal: fixedTotal,
      sevenDaySpending: sevenDay,
      forecast: forecast,
    );
  }
}
