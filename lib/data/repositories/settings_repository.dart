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

  bool get notificationsEnabled;

  bool get billRemindersEnabled;

  bool get warningEnabled;

  bool get dailyReminderEnabled;

  bool get notificationPermissionAsked;

  Future<void> setNotificationsEnabled(bool value);

  Future<void> setBillRemindersEnabled(bool value);

  Future<void> setWarningEnabled(bool value);

  Future<void> setDailyReminderEnabled(bool value);

  Future<void> setNotificationPermissionAsked(bool value);

  Future<void> clearPayProfile();

  Future<void> clearAll();
}

class LocalSettingsRepository implements SettingsRepository {
  LocalSettingsRepository(this._preferences, this._database);

  static const _onboardingKey = 'onboarding_selesai';
  static const _salaryKey = 'gaji_bulanan';
  static const _paydayKey = 'tanggal_gajian';
  static const _savingsKey = 'persen_tabungan';
  static const _patternKey = 'pola_gajian';
  static const _secondPaydayKey = 'tanggal_gajian_kedua';
  static const _notificationsKey = 'notifikasi_aktif';
  static const _billRemindersKey = 'pengingat_tagihan_aktif';
  static const _warningKey = 'peringatan_dini_aktif';
  static const _dailyReminderKey = 'pengingat_harian_aktif';
  static const _permissionAskedKey = 'izin_notifikasi_diminta';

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
    final patternIndex = _preferences.getInt(_patternKey) ?? 0;
    final pattern = patternIndex >= 0 && patternIndex < PayPattern.values.length
        ? PayPattern.values[patternIndex]
        : PayPattern.monthly;
    final secondPayday = _preferences.getInt(_secondPaydayKey) ?? 15;
    if (salary <= 0) return null;
    final validPayday = switch (pattern) {
      PayPattern.weekly => payday >= 1 && payday <= 7,
      _ => payday >= 1 && payday <= 31,
    };
    if (!validPayday) return null;
    return PayProfile(
      salary: salary,
      payday: payday,
      savingsPercent: savingsPercent,
      pattern: pattern,
      secondPayday: secondPayday,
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
    final validPayday = switch (profile.pattern) {
      PayPattern.weekly => profile.payday >= 1 && profile.payday <= 7,
      _ => profile.payday >= 1 && profile.payday <= 31,
    };
    if (!validPayday) {
      throw ArgumentError.value(
        profile.payday,
        'payday',
        'Tanggal tidak valid',
      );
    }
    await _preferences.setInt(_salaryKey, profile.salary);
    await _preferences.setInt(_paydayKey, profile.payday);
    await _preferences.setInt(_savingsKey, profile.savingsPercent);
    await _preferences.setInt(_patternKey, profile.pattern.index);
    await _preferences.setInt(_secondPaydayKey, profile.secondPayday);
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

  @override
  bool get notificationsEnabled =>
      _preferences.getBool(_notificationsKey) ?? true;

  @override
  bool get billRemindersEnabled =>
      _preferences.getBool(_billRemindersKey) ?? true;

  @override
  Future<void> setNotificationsEnabled(bool value) async {
    await _preferences.setBool(_notificationsKey, value);
  }

  @override
  Future<void> setBillRemindersEnabled(bool value) async {
    await _preferences.setBool(_billRemindersKey, value);
  }

  @override
  bool get warningEnabled => _preferences.getBool(_warningKey) ?? true;

  @override
  bool get dailyReminderEnabled =>
      _preferences.getBool(_dailyReminderKey) ?? true;

  @override
  bool get notificationPermissionAsked =>
      _preferences.getBool(_permissionAskedKey) ?? false;

  @override
  Future<void> setWarningEnabled(bool value) async {
    await _preferences.setBool(_warningKey, value);
  }

  @override
  Future<void> setDailyReminderEnabled(bool value) async {
    await _preferences.setBool(_dailyReminderKey, value);
  }

  @override
  Future<void> setNotificationPermissionAsked(bool value) async {
    await _preferences.setBool(_permissionAskedKey, value);
  }

  @override
  Future<void> clearPayProfile() async {
    await _preferences.remove(_salaryKey);
    await _preferences.remove(_paydayKey);
    await _preferences.remove(_savingsKey);
    await _preferences.remove(_patternKey);
    await _preferences.remove(_secondPaydayKey);
  }

  @override
  Future<void> clearAll() async {
    await _preferences.clear();
  }
}
