import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/date/calendar.dart';
import '../../../data/providers.dart';
import '../../../domain/calculators/pay_cycle.dart';
import '../../../domain/calculators/safe_daily_amount.dart';
import '../../../domain/models/expense.dart';
import '../../../domain/models/pay_profile.dart';

class HomeState {
  const HomeState({
    required this.profile,
    required this.cycle,
    required this.plan,
    required this.todayExpenses,
    required this.fixedCostsTotal,
  });

  final PayProfile profile;
  final PayCycle cycle;
  final SafeDailyAmount plan;
  final List<Expense> todayExpenses;
  final int fixedCostsTotal;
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
    final cycle =
        ref.watch(currentCycleProvider) ??
        currentPayCycle(ref.watch(nowProvider)(), profile.payday);
    final todayKey = toDateKey(ref.watch(nowProvider)());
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
      today: ref.watch(nowProvider)(),
      spentBeforeToday: spentBeforeToday,
      spentToday: spentToday,
    );

    return HomeState(
      profile: profile,
      cycle: cycle,
      plan: plan,
      todayExpenses: todayExpenses,
      fixedCostsTotal: fixedTotal,
    );
  }
}
