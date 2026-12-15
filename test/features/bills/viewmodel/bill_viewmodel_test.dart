import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/data/notifications/notification_service.dart';
import 'package:upahku/data/repositories/local_data_repository.dart';
import 'package:upahku/data/repositories/parameter_repository.dart';
import 'package:upahku/data/repositories/settings_repository.dart';
import 'package:upahku/domain/models/bill.dart';
import 'package:upahku/features/bills/viewmodel/bill_viewmodel.dart';
import 'package:upahku/features/settings/viewmodel/settings_viewmodel.dart';

import '../../../support/fake_repositories.dart';

class _FakeLocalData implements LocalDataRepository {
  @override
  Future<void> clearFinancialData() async {}

  @override
  Future<void> resetDevice() async {}
}

class _FakeNotificationService extends NotificationService {
  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> sync({
    required SettingsRepository settings,
    required List<Bill> bills,
    required int dailyLimit,
  }) async {}
}

void main() {
  test('tandai lunas membuat pengeluaran otomatis', () async {
    final now = DateTime(2026, 11, 25, 12);
    final bills = FakeBillRepository(
      initialBills: [
        Bill(
          id: 1,
          name: 'Kos',
          amount: 1800000,
          dueDate: DateTime(2026, 11, 25),
          monthlyRecurring: true,
          paid: false,
        ),
      ],
    );
    final expenses = FakeExpenseRepository();
    final settings = FakeSettingsRepository();
    final settingsViewModel = SettingsViewModel(
      settings,
      _FakeLocalData(),
      _FakeNotificationService(),
      bills,
      InMemoryParameterRepository(),
    );
    final viewModel = BillViewModel(
      bills,
      expenses,
      settingsViewModel,
      () => now,
    );
    addTearDown(viewModel.dispose);
    addTearDown(settingsViewModel.dispose);

    await pumpEventQueue();
    final bill = viewModel.bills.single;
    expect(await viewModel.markPaid(bill), isTrue);

    expect(bills.bills.single.paid, isTrue);
    expect(expenses.expenses, hasLength(1));
    expect(expenses.expenses.single.amount, 1800000);
    expect(expenses.expenses.single.date, DateTime(2026, 11, 25));
  });

  test('tagihan dengan jatuh tempo bulan depan tetap tersimpan', () async {
    final now = DateTime(2026, 11, 25, 12);
    final bills = FakeBillRepository();
    final expenses = FakeExpenseRepository();
    final settings = FakeSettingsRepository();
    final settingsViewModel = SettingsViewModel(
      settings,
      _FakeLocalData(),
      _FakeNotificationService(),
      bills,
      InMemoryParameterRepository(),
    );
    final viewModel = BillViewModel(
      bills,
      expenses,
      settingsViewModel,
      () => now,
    );
    addTearDown(viewModel.dispose);
    addTearDown(settingsViewModel.dispose);
    await pumpEventQueue();

    final saved = await viewModel.add(
      Bill(
        name: 'Internet',
        amount: 100000,
        dueDate: DateTime(2026, 12, 17),
        monthlyRecurring: true,
        paid: false,
      ),
    );
    await pumpEventQueue();

    expect(saved, isTrue);
    expect(bills.bills.single.name, 'Internet');
    expect(bills.bills.single.dueDate, DateTime(2026, 12, 17));
    expect(viewModel.bills.single.dueDate, DateTime(2026, 12, 17));
  });
}
