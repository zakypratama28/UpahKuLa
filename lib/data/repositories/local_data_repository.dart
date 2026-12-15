import '../../core/session/session_manager.dart';
import '../db/app_database.dart';
import 'settings_repository.dart';

abstract interface class LocalDataRepository {
  Future<void> clearFinancialData();

  Future<void> resetDevice();
}

class DriftLocalDataRepository implements LocalDataRepository {
  const DriftLocalDataRepository({
    required this.database,
    required this.settings,
    required this.session,
  });

  final AppDatabase database;
  final SettingsRepository settings;
  final SessionManager session;

  @override
  Future<void> clearFinancialData() async {
    final userId = session.currentUserId;
    if (userId == null) return;
    await database.clearFinancialDataForUser(userId);
    await settings.clearPayProfile();
  }

  @override
  Future<void> resetDevice() async {
    await database.deleteAllData();
    await settings.clearAll();
  }
}
