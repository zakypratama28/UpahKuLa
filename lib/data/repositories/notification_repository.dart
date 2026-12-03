import '../../domain/models/app_notification.dart';

abstract interface class NotificationRepository {
  Future<List<AppNotification>> getAll();

  Future<AppNotification?> getById(int id);

  Future<void> add(AppNotification notification);

  Future<void> update(AppNotification notification);

  Future<void> delete(int id);

  Future<void> markAllRead();
}

/// Data notifikasi sementara; cukup untuk demonstrasi MVVM.
class InMemoryNotificationRepository implements NotificationRepository {
  InMemoryNotificationRepository({required DateTime now}) {
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    _items = [
      AppNotification(
        id: _nextId++,
        title: 'Peringatan dini',
        body:
            'Uangmu diperkirakan habis sebelum gajian. Lihat tiga langkah '
            'yang bisa dicoba.',
        type: AppNotificationType.warning,
        createdAt: today.add(const Duration(hours: 7)),
        route: '/peringatan',
      ),
      AppNotification(
        id: _nextId++,
        title: 'Tagihan H-3',
        body: 'Listrik token Rp185.000 jatuh tempo dalam 3 hari.',
        type: AppNotificationType.bill,
        createdAt: today.add(const Duration(hours: 7, minutes: 5)),
        route: '/tagihan',
      ),
      AppNotification(
        id: _nextId++,
        title: 'Kontak OJK diperbarui',
        body: 'Nomor WhatsApp dan alamat ojk.go.id sudah diperbarui.',
        type: AppNotificationType.info,
        createdAt: yesterday.add(const Duration(hours: 9, minutes: 15)),
        isRead: true,
        route: '/legalitas',
      ),
      AppNotification(
        id: _nextId++,
        title: 'Kos bulanan lunas',
        body: 'Pengeluaran Rp1.800.000 dicatat otomatis.',
        type: AppNotificationType.success,
        createdAt: yesterday.add(const Duration(hours: 8, minutes: 30)),
        isRead: true,
        route: '/tagihan',
      ),
    ];
  }

  late List<AppNotification> _items;
  int _nextId = 1;

  @override
  Future<List<AppNotification>> getAll() async {
    final items = List<AppNotification>.of(_items)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  @override
  Future<AppNotification?> getById(int id) async {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<void> add(AppNotification notification) async {
    _items.add(
      AppNotification(
        id: _nextId++,
        title: notification.title,
        body: notification.body,
        type: notification.type,
        createdAt: notification.createdAt,
        isRead: notification.isRead,
        route: notification.route,
      ),
    );
  }

  @override
  Future<void> update(AppNotification notification) async {
    final index = _items.indexWhere((item) => item.id == notification.id);
    if (index >= 0) _items[index] = notification;
  }

  @override
  Future<void> delete(int id) async {
    _items.removeWhere((item) => item.id == id);
  }

  @override
  Future<void> markAllRead() async {
    _items = _items
        .map((item) => item.isRead ? item : item.copyWith(isRead: true))
        .toList(growable: false);
  }
}
