import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/data/notifications/notification_service.dart';
import 'package:upahku/data/providers.dart';
import 'package:upahku/data/repositories/settings_repository.dart';
import 'package:upahku/domain/models/bill.dart';
import 'package:upahku/features/notifications/viewmodel/notifications_viewmodel.dart';

import '../../../support/fake_repositories.dart';

class _FakeNotificationService extends NotificationService {
  @override
  Future<void> sync({
    required SettingsRepository settings,
    required List<Bill> bills,
    required int dailyLimit,
  }) async {}

  @override
  Future<bool> requestPermission() async => true;
}

void main() {
  test('preferensi notifikasi disimpan dan status baca dibagikan', () async {
    final repository = FakeSettingsRepository();
    final container = ProviderContainer(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(repository),
        billRepositoryProvider.overrideWithValue(FakeBillRepository()),
        notificationServiceProvider.overrideWithValue(
          _FakeNotificationService(),
        ),
      ],
    );
    addTearDown(container.dispose);

    final notifier = container.read(notificationSettingsProvider.notifier);
    expect(container.read(notificationSettingsProvider).unreadCount, 2);

    await notifier.toggleBillReminders(false);
    expect(repository.billRemindersEnabled, isFalse);
    expect(
      container.read(notificationSettingsProvider).billRemindersEnabled,
      isFalse,
    );
    expect(container.read(notificationSettingsProvider).unreadCount, 1);

    await notifier.toggleNotifications(false);
    expect(repository.notificationsEnabled, isFalse);
    expect(container.read(notificationSettingsProvider).unreadCount, 0);

    notifier.markAllRead();
    expect(container.read(notificationSettingsProvider).unreadCount, 0);
  });
}
