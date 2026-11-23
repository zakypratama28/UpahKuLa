import 'package:shared_preferences/shared_preferences.dart';

import '../../core/params/app_params.dart';
import '../../domain/models/fixed_cost.dart';
import '../../domain/models/pay_profile.dart';
import '../db/app_database.dart';

abstract interface class SettingsRepository {
  bool get onboardingDone;

  bool get setupComplete;

  PayProfile? get payProfile;

  Future<void> setOnboardingDone(bool value);

  Future<void> savePayProfile(PayProfile profile);

  Stream<List<FixedCost>> watchFixedCosts();

  Future<void> saveFixedCosts(List<FixedCost> costs);
}

class LocalSettingsRepository implements SettingsRepository {
  LocalSettingsRepository(this._preferences, this._database);

  static const _onboardingKey = 'onboarding_selesai';
  static const _salaryKey = 'gaji_bulanan';
  static const _paydayKey = 'tanggal_gajian';
  static const _savingsKey = 'persen_tabungan';

  final SharedPreferences _preferences;
  final AppDatabase _database;

  @override
  bool get onboardingDone => _preferences.getBool(_onboardingKey) ?? false;

  @override
  PayProfile? get payProfile {
    final salary = _preferences.getInt(_salaryKey) ?? 0;
    final payday = _preferences.getInt(_paydayKey) ?? 0;
    final savingsPercent =
        (_preferences.getInt(_savingsKey) ?? AppParams.defaultSavingsPercent)
            .clamp(0, 100);
    if (salary <= 0 || payday < 1 || payday > 31) return null;
    return PayProfile(
      salary: salary,
      payday: payday,
      savingsPercent: savingsPercent,
    );
  }

  @override
  bool get setupComplete => payProfile != null;

  @override
  Future<void> setOnboardingDone(bool value) async {
    await _preferences.setBool(_onboardingKey, value);
  }

  @override
  Future<void> savePayProfile(PayProfile profile) async {
    if (profile.salary <= 0) {
      throw ArgumentError.value(profile.salary, 'salary', 'Gaji harus > 0');
    }
    if (profile.payday < 1 || profile.payday > 31) {
      throw ArgumentError.value(profile.payday, 'payday', 'Tanggal 1-31');
    }
    await _preferences.setInt(_salaryKey, profile.salary);
    await _preferences.setInt(_paydayKey, profile.payday);
    await _preferences.setInt(_savingsKey, profile.savingsPercent);
  }

  @override
  Stream<List<FixedCost>> watchFixedCosts() {
    return _database.watchFixedCosts().map(
      (rows) => rows
          .map(
            (row) => FixedCost(
              id: row.id,
              name: row.nama,
              type: row.jenis,
              amount: row.nominal,
            ),
          )
          .toList(growable: false),
    );
  }

  @override
  Future<void> saveFixedCosts(List<FixedCost> costs) {
    final rows = costs
        .where((cost) => cost.amount > 0)
        .map(
          (cost) => FixedCostsCompanion.insert(
            nama: cost.name,
            jenis: cost.type,
            nominal: cost.amount,
          ),
        )
        .toList(growable: false);
    return _database.replaceFixedCosts(rows);
  }
}
