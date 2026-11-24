import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../core/params/app_params.dart';
import '../../domain/models/bill.dart';
import '../repositories/settings_repository.dart';

/// Penjadwal notifikasi lokal. Tidak memakai server.
class NotificationService {
  NotificationService([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const _dailyId = 1000;
  static const _billIdBase = 2000;
  static const _channelId = 'upahku_pengingat';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _ready = false;

  Future<void> _ensureReady() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } on Object {
      // Zona perangkat tidak dikenali: jadwal tetap jalan memakai UTC.
    }
    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _ready = true;
  }

  Future<bool> requestPermission() async {
    await _ensureReady();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.requestNotificationsPermission() ?? true;
  }

  Future<void> sync({
    required SettingsRepository settings,
    required List<Bill> bills,
    required int dailyLimit,
  }) async {
    await _ensureReady();
    await _plugin.cancelAll();
    if (!settings.notificationsEnabled) return;
    if (settings.dailyReminderEnabled) {
      await _scheduleDailyReminder(dailyLimit);
    }
    if (settings.billRemindersEnabled) {
      await _scheduleBills(bills);
    }
  }

  Future<void> _scheduleDailyReminder(int dailyLimit) async {
    final body = dailyLimit > 0
        ? 'Batas aman hari ini Rp$dailyLimit. Cukup tiga ketukan.'
        : 'Cukup tiga ketukan: nominal, kategori, simpan.';
    await _plugin.zonedSchedule(
      _dailyId,
      'Sudah catat pengeluaran hari ini?',
      body,
      _nextAt(AppParams.dailyReminderHour),
      _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> _scheduleBills(List<Bill> bills) async {
    final now = DateTime.now();
    var id = _billIdBase;
    for (final bill in bills) {
      if (bill.paid) continue;
      for (final daysBefore in {bill.reminderDays, 1}) {
        if (daysBefore <= 0) continue;
        final when = DateTime(
          bill.dueDate.year,
          bill.dueDate.month,
          bill.dueDate.day - daysBefore,
          AppParams.billReminderHour,
        );
        if (!when.isAfter(now)) continue;
        await _plugin.zonedSchedule(
          id++,
          daysBefore == 1
              ? '${bill.name} jatuh tempo besok'
              : '${bill.name} jatuh tempo H-$daysBefore',
          'Tagihan Rp${bill.amount} segera jatuh tempo.',
          tz.TZDateTime.from(when, tz.local),
          _details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    }
  }

  tz.TZDateTime _nextAt(int hour) {
    final now = tz.TZDateTime.now(tz.local);
    var next = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
    );
    if (!next.isAfter(now)) {
      next = next.add(const Duration(days: 1));
    }
    return next;
  }

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      'Pengingat UpahKu',
      channelDescription: 'Pengingat tagihan dan catat pengeluaran harian.',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    ),
  );
}
