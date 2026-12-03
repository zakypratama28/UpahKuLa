import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/features/expense/viewmodel/add_expense_viewmodel.dart';

import '../../../support/fake_repositories.dart';

void main() {
  test('menyimpan pengeluaran dengan tiga isian utama', () async {
    final repository = FakeExpenseRepository();
    final viewModel = AddExpenseViewModel(
      repository,
      () => DateTime(2026, 11, 23, 12, 30),
    );

    viewModel.updateAmount(18000);
    viewModel.selectCategory('Makan');
    viewModel.updateNote('Makan siang di kantin');

    expect(viewModel.state.isValid, isTrue);
    expect(await viewModel.save(), isTrue);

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
    final viewModel = AddExpenseViewModel(
      repository,
      () => DateTime(2026, 11, 23, 12, 30),
    );

    viewModel.updateAmount(25000);
    viewModel.selectCategory('Transport');
    viewModel.updateDate(DateTime(2026, 11, 21));

    expect(await viewModel.save(), isTrue);
    expect(repository.expenses.single.date, DateTime(2026, 11, 21));
  });

  test('tidak menyimpan tanpa nominal atau kategori', () async {
    final repository = FakeExpenseRepository();
    final viewModel = AddExpenseViewModel(repository, DateTime.now);

    expect(await viewModel.save(), isFalse);
    expect(repository.expenses, isEmpty);
  });
}
