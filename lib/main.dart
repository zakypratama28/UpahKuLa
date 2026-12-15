import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/app_providers.dart';
import 'app/router.dart';
import 'app/theme/app_colors.dart';
import 'core/session/session_manager.dart';
import 'data/db/app_database.dart';
import 'data/notifications/notification_service.dart';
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
  await _migratePerAccountStorage(preferences, database);
  final session = SessionManager.instance;
  final now = DateTime.now;
  final settings = LocalSettingsRepository(preferences, database, session);
  final authRepository = LocalAuthRepository(
    database: database,
    preferences: preferences,
  );
  final expenseRepository = DriftExpenseRepository(database, session);
  final billRepository = DriftBillRepository(database, session);
  final localData = DriftLocalDataRepository(
    database: database,
    settings: settings,
    session: session,
  );
  final notifications = NotificationService();
  final notificationRepository = InMemoryNotificationRepository(now: now());
  final parameterRepository = InMemoryParameterRepository();

  final auth = AuthViewModel(authRepository);
  await auth.loadCurrentUser();
  final profile = ProfileViewModel(settings, localData, now);
  await profile.reload();
  final router = createRouter(auth: auth, profile: profile);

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
      child: UpahKuApp(router: router),
    ),
  );
}

/// Versi lama menyimpan data tanpa pemilik akun. Pindahkan sekali ke user
/// pertama agar akun lama tetap utuh dan akun baru mulai kosong.
Future<void> _migratePerAccountStorage(
  SharedPreferences preferences,
  AppDatabase database,
) async {
  const flagKey = 'migrasi_per_akun_v1';
  if (preferences.getBool(flagKey) ?? false) return;
  final ownerId = await database.oldestUserId();
  if (ownerId != null) {
    await database.assignUnassignedDataToUser(ownerId);
    await LocalSettingsRepository.migrateLegacyProfile(preferences, ownerId);
  }
  await preferences.setBool(flagKey, true);
}
