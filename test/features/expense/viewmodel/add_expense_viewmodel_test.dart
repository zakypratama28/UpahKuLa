import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/data/providers.dart';
import 'package:upahku/features/expense/viewmodel/add_expense_viewmodel.dart';

import '../../../support/fake_repositories.dart';

void main() {
  test('menyimpan pengeluaran dengan tiga isian utama', () async {
    final repository = FakeExpenseRepository();
    final container = ProviderContainer(
      overrides: [
        expenseRepositoryProvider.overrideWithValue(repository),
        nowProvider.overrideWithValue(() => DateTime(2026, 11, 23, 12, 30)),
      ],
    );
    addTearDown(container.dispose);

    final notifier = container.read(addExpenseViewModelProvider.notifier);
    notifier.updateAmount(18000);
    notifier.selectCategory('Makan');
    notifier.updateNote('Makan siang di kantin');

    expect(container.read(addExpenseViewModelProvider).isValid, isTrue);
    expect(await notifier.save(), isTrue);

    expect(repository.expenses, hasLength(1));
    final expense = repository.expenses.single;
    expect(expense.amount, 18000);
    expect(expense.category, 'Makan');
    expect(expense.note, 'Makan siang di kantin');
    expect(expense.date, DateTime(2026, 11, 23));
    expect(expense.createdAt, DateTime(2026, 11, 23, 12, 30));
  });

  test('menyimpan pengeluaran pada tanggal yang dipilih', () async {
    final repository = FakeExpenseRepository();
    final container = ProviderContainer(
      overrides: [
        expenseRepositoryProvider.overrideWithValue(repository),
        nowProvider.overrideWithValue(() => DateTime(2026, 11, 23, 12, 30)),
      ],
    );
    addTearDown(container.dispose);

    final notifier = container.read(addExpenseViewModelProvider.notifier);
    notifier.updateAmount(25000);
    notifier.selectCategory('Transport');
    notifier.updateDate(DateTime(2026, 11, 21));

    expect(await notifier.save(), isTrue);
    expect(repository.expenses.single.date, DateTime(2026, 11, 21));
  });

  test('tidak menyimpan tanpa nominal atau kategori', () async {
    final repository = FakeExpenseRepository();
    final container = ProviderContainer(
      overrides: [expenseRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);

    final notifier = container.read(addExpenseViewModelProvider.notifier);
    expect(await notifier.save(), isFalse);
    expect(repository.expenses, isEmpty);
  });
}
