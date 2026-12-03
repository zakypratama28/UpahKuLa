import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/data/repositories/notification_repository.dart';
import 'package:upahku/features/notifications/viewmodel/notification_viewmodel.dart';

void main() {
  test('daftar notifikasi bisa ditandai dibaca semua', () async {
    final now = DateTime(2026, 11, 25, 12);
    final repository = InMemoryNotificationRepository(now: now);
    final viewModel = NotificationViewModel(repository, () => now);

    await pumpEventQueue();

    expect(viewModel.items, hasLength(4));
    expect(viewModel.todayItems, hasLength(2));
    expect(viewModel.yesterdayItems, hasLength(2));
    expect(viewModel.unreadCount, 2);

    await viewModel.markAllRead();

    expect(viewModel.unreadCount, 0);
    expect(viewModel.items.every((item) => item.isRead), isTrue);
  });
}
