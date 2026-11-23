import 'package:upahku/data/repositories/auth_repository.dart';
import 'package:upahku/data/repositories/expense_repository.dart';
import 'package:upahku/data/repositories/settings_repository.dart';
import 'package:upahku/domain/models/expense.dart';
import 'package:upahku/domain/models/fixed_cost.dart';
import 'package:upahku/domain/models/pay_profile.dart';
import 'package:upahku/domain/models/user.dart';
import 'package:upahku/data/repositories/auth_repository.dart';
import 'package:upahku/data/repositories/settings_repository.dart';

class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository({
    this.onboardingDone = false,
    this.payProfile,
    List<FixedCost>? fixedCosts,
  }) : fixedCosts = fixedCosts ?? [];

  @override
  bool onboardingDone;

  @override
  PayProfile? payProfile;

  List<FixedCost> fixedCosts;

  @override
  bool get setupComplete => payProfile != null;

  @override
  Future<void> setOnboardingDone(bool value) async {
    onboardingDone = value;
  }

  @override
  Future<void> savePayProfile(PayProfile profile) async {
    payProfile = profile;
  }

  @override
  Stream<List<FixedCost>> watchFixedCosts() {
    return Stream<List<FixedCost>>.value(fixedCosts);
  }

  @override
  Future<void> saveFixedCosts(List<FixedCost> costs) async {
    fixedCosts = costs;
  }
}

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.currentUserValue});

  User? currentUserValue;

  @override
  Future<User?> currentUser() async => currentUserValue;

  @override
  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    currentUserValue = User(id: 1, name: name, email: email);
    return currentUserValue!;
  }

  @override
  Future<User> login({
    required String email,
    required String password,
  }) async {
    currentUserValue = User(id: 1, name: 'Pengguna', email: email);
    return currentUserValue!;
  }

  @override
  Future<void> logout() async {
    currentUserValue = null;
  }
}
class FakeExpenseRepository implements ExpenseRepository {
  FakeExpenseRepository({List<Expense> initialExpenses = const []})
    : expenses = List<Expense>.of(initialExpenses),
      _nextId = initialExpenses.length + 1;

  final List<Expense> expenses;
  int _nextId;

  @override
  Future<void> addExpense(Expense expense) async {
    expenses.add(
      Expense(
        id: _nextId++,
        date: expense.date,
        amount: expense.amount,
        category: expense.category,
        note: expense.note,
        createdAt: expense.createdAt,
      ),
    );
  }

  @override
  Future<void> deleteExpense(int id) async {
    expenses.removeWhere((expense) => expense.id == id);
  }

  @override
  Stream<List<Expense>> watchExpensesBetween(
    DateTime startInclusive,
    DateTime endExclusive,
  ) {
    final filtered = expenses
        .where((expense) {
          final date = DateTime(
            expense.date.year,
            expense.date.month,
            expense.date.day,
          );
          return !date.isBefore(startInclusive) && date.isBefore(endExclusive);
        })
        .toList(growable: false);
    return Stream<List<Expense>>.value(filtered);
  }
}
