import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/db/app_database.dart';
import '../data/notifications/notification_service.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/bill_repository.dart';
import '../data/repositories/expense_repository.dart';
import '../data/repositories/local_data_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../features/auth/viewmodel/auth_viewmodel.dart';
import '../features/expense/viewmodel/add_expense_viewmodel.dart';
import '../features/expense/viewmodel/expense_viewmodel.dart';
import '../features/home/viewmodel/home_viewmodel.dart';
import '../features/profile/viewmodel/profile_viewmodel.dart';
import '../features/setup/viewmodel/setup_viewmodel.dart';

/// Titik injeksi tunggal untuk MVVM berbasis provider.
List<SingleChildWidget> buildAppProviders({
  required SharedPreferences preferences,
  required AppDatabase database,
  required SettingsRepository settings,
  required AuthRepository authRepository,
  required ExpenseRepository expenseRepository,
  required BillRepository billRepository,
  required LocalDataRepository localData,
  required NotificationService notifications,
  required DateTime Function() now,
  required AuthViewModel auth,
  required ProfileViewModel profile,
}) {
  return [
    Provider<SharedPreferences>.value(value: preferences),
    Provider<AppDatabase>.value(value: database),
    Provider<SettingsRepository>.value(value: settings),
    Provider<AuthRepository>.value(value: authRepository),
    Provider<ExpenseRepository>.value(value: expenseRepository),
    Provider<BillRepository>.value(value: billRepository),
    Provider<LocalDataRepository>.value(value: localData),
    Provider<NotificationService>.value(value: notifications),
    Provider<DateTime Function()>.value(value: now),
    ChangeNotifierProvider<AuthViewModel>.value(value: auth),
    ChangeNotifierProvider<ProfileViewModel>.value(value: profile),
    ChangeNotifierProvider<SetupViewModel>(
      create: (_) => SetupViewModel(settings, now),
    ),
    ChangeNotifierProvider<ExpenseViewModel>(
      create: (context) =>
          ExpenseViewModel(context.read<ExpenseRepository>(), now),
    ),
    ChangeNotifierProvider<AddExpenseViewModel>(
      create: (context) =>
          AddExpenseViewModel(context.read<ExpenseRepository>(), now),
    ),
    ChangeNotifierProvider<HomeViewModel>(
      create: (context) => HomeViewModel(
        context.read<ProfileViewModel>(),
        context.read<ExpenseRepository>(),
        now,
      ),
    ),
  ];
}
