import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/app_providers.dart';
import 'app/router.dart';
import 'app/theme/app_colors.dart';
import 'data/db/app_database.dart';
import 'data/notifications/notification_service.dart';
import 'data/providers.dart';
import 'data/repositories/bill_repository.dart';
import 'data/repositories/expense_repository.dart';
import 'data/repositories/local_auth_repository.dart';
import 'data/repositories/local_data_repository.dart';
import 'data/repositories/notification_repository.dart';
import 'data/repositories/parameter_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'features/auth/viewmodel/auth_viewmodel.dart';
import 'features/profile/viewmodel/profile_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final database = AppDatabase();
  final now = DateTime.now;
  final settings = LocalSettingsRepository(preferences, database);
  final authRepository = LocalAuthRepository(
    database: database,
    preferences: preferences,
  );
  final expenseRepository = DriftExpenseRepository(database);
  final billRepository = DriftBillRepository(database);
  final localData = DriftLocalDataRepository(
    database: database,
    settings: settings,
  );
  final notifications = NotificationService();
  final notificationRepository = InMemoryNotificationRepository(now: now());
  final parameterRepository = InMemoryParameterRepository();

  final auth = AuthViewModel(authRepository);
  await auth.loadCurrentUser();
  final profile = ProfileViewModel(settings, localData, now);
  await profile.reload();
  final router = createRouter(settings, auth, refresh: profile);

  // Container Riverpod lama dipertahankan sampai semua layar pindah ke provider.
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(preferences),
      appDatabaseProvider.overrideWithValue(database),
      settingsRepositoryProvider.overrideWithValue(settings),
      authRepositoryProvider.overrideWithValue(authRepository),
      localDataRepositoryProvider.overrideWithValue(localData),
      expenseRepositoryProvider.overrideWithValue(expenseRepository),
      billRepositoryProvider.overrideWithValue(billRepository),
      notificationServiceProvider.overrideWithValue(notifications),
      nowProvider.overrideWithValue(now),
      authControllerProvider.overrideWith((ref) => auth),
    ],
  );

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: AppColors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.surface,
      systemNavigationBarDividerColor: AppColors.border,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(
    MultiProvider(
      providers: buildAppProviders(
        preferences: preferences,
        database: database,
        settings: settings,
        authRepository: authRepository,
        expenseRepository: expenseRepository,
        billRepository: billRepository,
        localData: localData,
        notifications: notifications,
        notificationRepository: notificationRepository,
        parameterRepository: parameterRepository,
        now: now,
        auth: auth,
        profile: profile,
      ),
      child: UncontrolledProviderScope(
        container: container,
        child: UpahKuApp(router: router),
      ),
    ),
  );
}
