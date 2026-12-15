import 'dart:async';

import 'package:upahku/data/repositories/auth_repository.dart';
import 'package:upahku/data/repositories/bill_repository.dart';
import 'package:upahku/data/repositories/expense_repository.dart';
import 'package:upahku/data/repositories/settings_repository.dart';
import 'package:upahku/domain/models/bill.dart';
import 'package:upahku/domain/models/expense.dart';
import 'package:upahku/domain/models/fixed_cost.dart';
import 'package:upahku/domain/models/pay_profile.dart';
import 'package:upahku/domain/models/user.dart';

class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository({
    this.onboardingDone = false,
    this.payProfile,
    List<FixedCost>? fixedCosts,
    this.notificationsEnabled = true,
    this.billRemindersEnabled = true,
    this.warningEnabled = true,
    this.dailyReminderEnabled = true,
    this.notificationPermissionAsked = false,
  }) : fixedCosts = fixedCosts ?? [];

  @override
  bool onboardingDone;

  @override
  PayProfile? payProfile;

  List<FixedCost> fixedCosts;

  @override
  bool notificationsEnabled;

  @override
  bool billRemindersEnabled;

  @override
  bool warningEnabled;

  @override
  bool dailyReminderEnabled;

  @override
  bool notificationPermissionAsked;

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

  @override
  Future<void> setNotificationsEnabled(bool value) async {
    notificationsEnabled = value;
  }

  @override
  Future<void> setBillRemindersEnabled(bool value) async {
    billRemindersEnabled = value;
  }

  @override
  Future<void> setWarningEnabled(bool value) async {
    warningEnabled = value;
  }

  @override
  Future<void> setDailyReminderEnabled(bool value) async {
    dailyReminderEnabled = value;
  }

  @override
  Future<void> setNotificationPermissionAsked(bool value) async {
    notificationPermissionAsked = value;
  }

  @override
  Future<void> clearPayProfile() async {
    payProfile = null;
  }

  @override
  Future<void> clearAll() async {
    payProfile = null;
    onboardingDone = false;
    fixedCosts = [];
    notificationPermissionAsked = false;
  }
}

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.currentUserValue, this.registerError});

  User? currentUserValue;
  final String? registerError;

  @override
  Future<User?> currentUser() async => currentUserValue;

  @override
  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (registerError != null) throw StateError(registerError!);
    currentUserValue = User(id: 1, name: name, email: email);
    return currentUserValue!;
  }

  @override
  Future<User> login({required String email, required String password}) async {
    currentUserValue = User(id: 1, name: 'Pengguna', email: email);
    return currentUserValue!;
  }

  @override
  Future<User> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    currentUserValue = User(
      id: currentUserValue?.id ?? 1,
      name: currentUserValue?.name ?? 'Pengguna',
      email: email,
    );
    return currentUserValue!;
  }

  @override
  Future<void> logout() async {
    currentUserValue = null;
  }
}

class FakeBillRepository implements BillRepository {
  FakeBillRepository({List<Bill> initialBills = const []})
    : bills = List<Bill>.of(initialBills);

  final List<Bill> bills;
  final _changes = StreamController<List<Bill>>.broadcast();

  void _emit() => _changes.add(List<Bill>.of(bills));

  @override
  Stream<List<Bill>> watchAll() async* {
    yield List<Bill>.of(bills);
    yield* _changes.stream;
  }

  @override
  Future<void> add(Bill bill) async {
    bills.add(bill);
    _emit();
  }

  @override
  Future<void> update(Bill bill) async {
    final index = bills.indexWhere((item) => item.id == bill.id);
    if (index >= 0) {
      bills[index] = bill;
      _emit();
    }
  }

  @override
  Future<void> markPaid(int id, DateTime paidDate) async {
    final index = bills.indexWhere((bill) => bill.id == id);
    if (index < 0) return;
    final bill = bills[index];
    bills[index] = Bill(
      id: bill.id,
      name: bill.name,
      amount: bill.amount,
      dueDate: bill.dueDate,
      monthlyRecurring: bill.monthlyRecurring,
      paid: true,
      paidDate: paidDate,
      reminderDays: bill.reminderDays,
    );
    _emit();
  }

  @override
  Future<void> delete(int id) async {
    bills.removeWhere((bill) => bill.id == id);
    _emit();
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
  Stream<List<Expense>> watchAllExpenses() {
    return Stream<List<Expense>>.value(
      List<Expense>.of(expenses)..sort((a, b) => b.date.compareTo(a.date)),
    );
  }

  @override
  Future<Expense?> getExpense(int id) async {
    for (final expense in expenses) {
      if (expense.id == id) return expense;
    }
    return null;
  }

  @override
  Future<void> updateExpense(Expense expense) async {
    final index = expenses.indexWhere((item) => item.id == expense.id);
    if (index >= 0) expenses[index] = expense;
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
