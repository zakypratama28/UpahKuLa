import 'package:flutter/foundation.dart';

import '../../../data/notifications/notification_service.dart';
import '../../../data/repositories/bill_repository.dart';
import '../../../data/repositories/local_data_repository.dart';
import '../../../data/repositories/parameter_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../domain/models/app_parameter.dart';

/// ViewModel pengaturan: toggle notifikasi, parameter resmi, dan hapus data.
class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel(
    this._settings,
    this._localData,
    this._notifications,
    this._bills,
    this._parameters,
  ) {
    _notificationsEnabled = _settings.notificationsEnabled;
    _billRemindersEnabled = _settings.billRemindersEnabled;
    _warningEnabled = _settings.warningEnabled;
    _dailyReminderEnabled = _settings.dailyReminderEnabled;
    _loadParameter();
  }

  final SettingsRepository _settings;
  final LocalDataRepository _localData;
  final NotificationService _notifications;
  final BillRepository _bills;
  final ParameterRepository _parameters;

  late bool _notificationsEnabled;
  late bool _billRemindersEnabled;
  late bool _warningEnabled;
  late bool _dailyReminderEnabled;

  AppParameter? _parameter;
  bool _isClearing = false;
  String? _error;

  bool get notificationsEnabled => _notificationsEnabled;
  bool get billRemindersEnabled => _billRemindersEnabled;
  bool get warningEnabled => _warningEnabled;
  bool get dailyReminderEnabled => _dailyReminderEnabled;
  bool get notificationPermissionAsked => _settings.notificationPermissionAsked;
  AppParameter? get parameter => _parameter;
  bool get isClearing => _isClearing;
  String? get error => _error;

  Future<void> _loadParameter() async {
    try {
      _parameter = await _parameters.get();
    } on Object {
      _parameter = null;
    }
    notifyListeners();
  }

  Future<void> toggleNotifications(bool value) async {
    _notificationsEnabled = value;
    notifyListeners();
    await _settings.setNotificationsEnabled(value);
    await syncSchedules();
  }

  Future<void> toggleBillReminders(bool value) async {
    if (!await _ensurePermission(value)) return;
    _billRemindersEnabled = value;
    notifyListeners();
    await _settings.setBillRemindersEnabled(value);
    await syncSchedules();
  }

  Future<void> toggleWarning(bool value) async {
    if (!await _ensurePermission(value)) return;
    _warningEnabled = value;
    notifyListeners();
    await _settings.setWarningEnabled(value);
  }

  Future<void> toggleDailyReminder(bool value) async {
    if (!await _ensurePermission(value)) return;
    _dailyReminderEnabled = value;
    notifyListeners();
    await _settings.setDailyReminderEnabled(value);
    await syncSchedules();
  }

  Future<bool> _ensurePermission(bool enabling) async {
    if (!enabling || _notificationsEnabled) return true;
    return requestPermission();
  }

  Future<void> syncSchedules() async {
    try {
      final bills = await _bills.watchAll().first;
      await _notifications.sync(
        settings: _settings,
        bills: bills,
        dailyLimit: 0,
      );
    } on Object {
      // Notifikasi opsional; pengaturan tetap tersimpan.
    }
  }

  Future<bool> requestPermission() async {
    final granted = await _notifications.requestPermission();
    await _settings.setNotificationPermissionAsked(true);
    if (granted) {
      _notificationsEnabled = true;
      await _settings.setNotificationsEnabled(true);
      notifyListeners();
      await syncSchedules();
    }
    return granted;
  }

  Future<void> skipPermission() async {
    await _settings.setNotificationPermissionAsked(true);
    _notificationsEnabled = false;
    await _settings.setNotificationsEnabled(false);
    notifyListeners();
  }

  Future<bool> clearFinancialData() async {
    _isClearing = true;
    _error = null;
    notifyListeners();
    try {
      await _localData.clearFinancialData();
      _isClearing = false;
      notifyListeners();
      return true;
    } on Object {
      _isClearing = false;
      _error = 'Data belum bisa dihapus. Coba lagi.';
      notifyListeners();
      return false;
    }
  }

  Future<void> updateParameter(AppParameter value) async {
    await _parameters.update(value);
    _parameter = value;
    notifyListeners();
  }
}
