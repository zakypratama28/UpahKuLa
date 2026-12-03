import 'package:flutter/foundation.dart';

import '../../../core/date/calendar.dart';
import '../../../data/repositories/notification_repository.dart';
import '../../../domain/models/app_notification.dart';

/// ViewModel daftar notifikasi. Penjadwalan sistem ada di SettingsViewModel.
class NotificationViewModel extends ChangeNotifier {
  NotificationViewModel(this._repository, this._now) {
    load();
  }

  final NotificationRepository _repository;
  final DateTime Function() _now;

  List<AppNotification> _items = const [];
  bool _isLoading = true;
  String? _error;

  List<AppNotification> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get unreadCount => _items.where((item) => !item.isRead).length;

  List<AppNotification> get todayItems {
    final key = toDateKey(_now());
    return _items
        .where((item) => toDateKey(item.createdAt) == key)
        .toList(growable: false);
  }

  List<AppNotification> get yesterdayItems {
    final key = toDateKey(addDays(_now(), -1));
    return _items
        .where((item) => toDateKey(item.createdAt) == key)
        .toList(growable: false);
  }

  Future<void> load() async {
    try {
      _items = await _repository.getAll();
      _isLoading = false;
      _error = null;
      notifyListeners();
    } on Object {
      _isLoading = false;
      _error = 'Notifikasi belum bisa dimuat.';
      notifyListeners();
    }
  }

  Future<void> markRead(AppNotification notification) async {
    if (notification.isRead) return;
    final updated = notification.copyWith(isRead: true);
    try {
      await _repository.update(updated);
      _items = _items
          .map((item) => item.id == updated.id ? updated : item)
          .toList(growable: false);
      notifyListeners();
    } on Object {
      _error = 'Notifikasi belum bisa diperbarui.';
      notifyListeners();
    }
  }

  Future<void> markAllRead() async {
    try {
      await _repository.markAllRead();
      _items = _items
          .map((item) => item.isRead ? item : item.copyWith(isRead: true))
          .toList(growable: false);
      notifyListeners();
    } on Object {
      _error = 'Notifikasi belum bisa diperbarui.';
      notifyListeners();
    }
  }
}
