import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';

class NotificationSettingsState {
  const NotificationSettingsState({
    required this.notificationsEnabled,
    required this.billRemindersEnabled,
    required this.warningEnabled,
    required this.dailyReminderEnabled,
    required this.read,
  });

  final bool notificationsEnabled;
  final bool billRemindersEnabled;
  final bool warningEnabled;
  final bool dailyReminderEnabled;
  final bool read;

  int get unreadCount {
    if (read || !notificationsEnabled) return 0;
    return billRemindersEnabled ? 2 : 1;
  }

  NotificationSettingsState copyWith({
    bool? notificationsEnabled,
    bool? billRemindersEnabled,
    bool? warningEnabled,
    bool? dailyReminderEnabled,
    bool? read,
  }) {
    return NotificationSettingsState(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      billRemindersEnabled: billRemindersEnabled ?? this.billRemindersEnabled,
      warningEnabled: warningEnabled ?? this.warningEnabled,
      dailyReminderEnabled: dailyReminderEnabled ?? this.dailyReminderEnabled,
      read: read ?? this.read,
    );
  }
}

final notificationSettingsProvider =
    NotifierProvider<NotificationSettingsViewModel, NotificationSettingsState>(
      NotificationSettingsViewModel.new,
    );

class NotificationSettingsViewModel
    extends Notifier<NotificationSettingsState> {
  @override
  NotificationSettingsState build() {
    final repository = ref.watch(settingsRepositoryProvider);
    return NotificationSettingsState(
      notificationsEnabled: repository.notificationsEnabled,
      billRemindersEnabled: repository.billRemindersEnabled,
      warningEnabled: repository.warningEnabled,
      dailyReminderEnabled: repository.dailyReminderEnabled,
      read: false,
    );
  }

  Future<void> toggleNotifications(bool value) async {
    state = state.copyWith(notificationsEnabled: value);
    await ref.read(settingsRepositoryProvider).setNotificationsEnabled(value);
    await syncSchedules();
  }

  Future<void> toggleBillReminders(bool value) async {
    if (!await _ensurePermission(value)) return;
    state = state.copyWith(billRemindersEnabled: value);
    await ref.read(settingsRepositoryProvider).setBillRemindersEnabled(value);
    await syncSchedules();
  }

  Future<void> toggleWarning(bool value) async {
    if (!await _ensurePermission(value)) return;
    state = state.copyWith(warningEnabled: value);
    await ref.read(settingsRepositoryProvider).setWarningEnabled(value);
  }

  Future<void> toggleDailyReminder(bool value) async {
    if (!await _ensurePermission(value)) return;
    state = state.copyWith(dailyReminderEnabled: value);
    await ref.read(settingsRepositoryProvider).setDailyReminderEnabled(value);
    await syncSchedules();
  }

  /// Saat pengguna menyalakan pengingat tetapi izin belum ada, minta dulu.
  Future<bool> _ensurePermission(bool enabling) async {
    if (!enabling || state.notificationsEnabled) return true;
    return requestPermission();
  }

  /// Menyusun ulang jadwal notifikasi dari pengaturan dan tagihan terbaru.
  /// Kegagalan penjadwalan tidak boleh mengganggu penyimpanan pengaturan.
  Future<void> syncSchedules() async {
    try {
      final bills = await ref
          .read(billRepositoryProvider)
          .watchAll()
          .first;
      await ref
          .read(notificationServiceProvider)
          .sync(
            settings: ref.read(settingsRepositoryProvider),
            bills: bills,
            dailyLimit: 0,
          );
    } on Object {
      // Notifikasi bersifat opsional; pengaturan tetap tersimpan.
    }
  }

  Future<bool> requestPermission() async {
    final granted = await ref
        .read(notificationServiceProvider)
        .requestPermission();
    await ref.read(settingsRepositoryProvider).setNotificationPermissionAsked(
      true,
    );
    if (granted) {
      state = state.copyWith(notificationsEnabled: true);
      await ref.read(settingsRepositoryProvider).setNotificationsEnabled(true);
      await syncSchedules();
    }
    return granted;
  }

  Future<void> skipPermission() async {
    await ref.read(settingsRepositoryProvider).setNotificationPermissionAsked(
      true,
    );
    state = state.copyWith(notificationsEnabled: false);
    await ref.read(settingsRepositoryProvider).setNotificationsEnabled(false);
  }

  void markAllRead() {
    state = state.copyWith(read: true);
  }
}
