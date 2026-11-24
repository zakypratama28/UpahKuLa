import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/data/providers.dart';
import 'package:upahku/domain/models/expense.dart';
import 'package:upahku/domain/models/fixed_cost.dart';
import 'package:upahku/domain/models/pay_profile.dart';
import 'package:upahku/features/home/viewmodel/home_viewmodel.dart';

import '../../../support/fake_repositories.dart';

void main() {
  test('beranda menghitung sisa uang aman dari pengeluaran hari ini', () async {
    final today = DateTime(2026, 11, 25, 12);
    final settings = FakeSettingsRepository(
      payProfile: const PayProfile(
        salary: 5357982,
        payday: 25,
        savingsPercent: 10,
      ),
      fixedCosts: const [
        FixedCost(name: 'Kos', type: FixedCostTypes.kos, amount: 1800000),
        FixedCost(
          name: 'Kiriman keluarga',
          type: FixedCostTypes.kiriman,
          amount: 500000,
        ),
        FixedCost(
          name: 'Cicilan',
          type: FixedCostTypes.cicilan,
          amount: 300000,
        ),
      ],
    );
    final expenses = FakeExpenseRepository(
      initialExpenses: [
        Expense(
          id: 1,
          date: today,
          amount: 18000,
          category: 'Makan',
          note: 'Makan siang',
          createdAt: today,
        ),
        Expense(
          id: 2,
          date: today,
          amount: 14000,
          category: 'Transport',
          note: 'Ojek ke pabrik',
          createdAt: today,
        ),
      ],
    );
    final container = ProviderContainer(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(settings),
        expenseRepositoryProvider.overrideWithValue(expenses),
        nowProvider.overrideWithValue(() => today),
      ],
    );
    addTearDown(container.dispose);

    final subscription = container.listen(
      homeViewModelProvider,
      (_, _) {},
      fireImmediately: true,
    );
    addTearDown(subscription.close);
    final state = await container.read(homeViewModelProvider.future);

    expect(state.fixedCostsTotal, 2600000);
    expect(state.plan.dailyLimit, 74073);
    expect(state.plan.spentToday, 32000);
    expect(state.plan.remainingToday, 42073);
    expect(state.plan.budget.savings, 535798);
    expect(state.todayExpenses, hasLength(2));
    expect(state.cycle.daysRemaining, 30);
    expect(state.remainingThisMonth, 2222190);
    expect(state.sevenDaySpending, hasLength(7));
    expect(state.forecast.atRisk, isFalse);
  });
}
