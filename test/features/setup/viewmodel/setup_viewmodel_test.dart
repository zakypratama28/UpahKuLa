import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/domain/models/fixed_cost.dart';
import 'package:upahku/domain/models/pay_profile.dart';
import 'package:upahku/features/setup/viewmodel/setup_viewmodel.dart';

import '../../../support/fake_repositories.dart';

SetupViewModel _viewModel(FakeSettingsRepository repository) {
  return SetupViewModel(repository, () => DateTime(2026, 11, 25));
}

void main() {
  test('pratinjau setup mengikuti contoh proposal', () async {
    final repository = FakeSettingsRepository();
    final notifier = _viewModel(repository);

    notifier.updateSalary(5357982);
    notifier.updatePayday(25);
    notifier.upsertFixedCost(
      index: 0,
      cost: const FixedCost(
        name: 'Kos',
        type: FixedCostTypes.kos,
        amount: 1800000,
      ),
    );
    notifier.upsertFixedCost(
      index: 1,
      cost: const FixedCost(
        name: 'Kirim ke keluarga',
        type: FixedCostTypes.kiriman,
        amount: 500000,
      ),
    );
    notifier.upsertFixedCost(
      index: 2,
      cost: const FixedCost(
        name: 'Cicilan',
        type: FixedCostTypes.cicilan,
        amount: 300000,
      ),
    );

    final state = notifier.state;
    expect(state.fixedCostsTotal, 2600000);
    expect(state.savingsAmount, 535798);
    expect(state.remainingBudget, 2222184);
    expect(state.daysRemaining, 30);
    expect(state.dailyAmount, 74073);
    expect(state.canSubmit, isTrue);

    expect(await notifier.save(), isTrue);
    expect(
      repository.payProfile,
      const PayProfile(salary: 5357982, payday: 25, savingsPercent: 10),
    );
    expect(repository.fixedCosts, hasLength(3));
    expect(repository.fixedCosts.first.name, 'Kos');
    expect(repository.fixedCosts.first.amount, 1800000);
    expect(repository.fixedCosts[1].type, FixedCostTypes.kiriman);
    expect(repository.fixedCosts[2].amount, 300000);
  });

  test('setup menolak gaji kosong dan tanggal gajian tidak valid', () async {
    final repository = FakeSettingsRepository();
    final notifier = _viewModel(repository);
    notifier.updatePayday(32);

    expect(notifier.state.canSubmit, isFalse);
    expect(await notifier.save(), isFalse);
    expect(repository.payProfile, isNull);
    expect(notifier.state.showValidation, isTrue);
  });

  test('biaya tetap berlebih menghasilkan peringatan dan nol', () {
    final repository = FakeSettingsRepository();
    final notifier = _viewModel(repository);
    notifier.updateSalary(1000000);
    notifier.updatePayday(25);
    notifier.upsertFixedCost(
      index: 0,
      cost: const FixedCost(
        name: 'Kos',
        type: FixedCostTypes.kos,
        amount: 1500000,
      ),
    );

    final state = notifier.state;
    expect(state.dailyAmount, 0);
    expect(state.isOverCommitted, isTrue);
    expect(state.canSubmit, isTrue);
  });

  test('gaji terisi tanpa tanggal gajian tidak dianggap kelebihan biaya', () {
    final repository = FakeSettingsRepository();
    final notifier = _viewModel(repository);
    notifier.updateSalary(1000000);

    final state = notifier.state;
    expect(state.savingsAmount, 100000);
    expect(state.remainingBudget, 900000);
    expect(state.dailyAmount, 0);
    expect(state.daysRemaining, 0);
    expect(state.isOverCommitted, isFalse);
    expect(state.canSubmit, isFalse);
  });

  test('tabungan 100 persen membuat Uang Aman Harian nol', () {
    final repository = FakeSettingsRepository();
    final notifier = _viewModel(repository);
    notifier.updateSalary(5357982);
    notifier.updatePayday(25);
    notifier.updateSavingsPercent(100);

    final state = notifier.state;
    expect(state.savingsAmount, 5357982);
    expect(state.remainingBudget, 0);
    expect(state.dailyAmount, 0);
    expect(state.isOverCommitted, isTrue);
  });
}
