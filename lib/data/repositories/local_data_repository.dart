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
  });

  final AppDatabase database;
  final SettingsRepository settings;

  @override
  Future<void> clearFinancialData() async {
    await database.clearFinancialData();
    await settings.clearPayProfile();
  }

  @override
  Future<void> resetDevice() async {
    await database.deleteAllData();
    await settings.clearAll();
  }
}
