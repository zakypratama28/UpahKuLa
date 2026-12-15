import 'dart:async';

import '../../domain/models/user.dart';

/// Singleton: satu sumber status masuk/keluar untuk seluruh aplikasi.
class SessionManager {
  SessionManager._();

  static final SessionManager instance = SessionManager._();

  User? _user;
  final _changes = StreamController<User?>.broadcast();

  User? get currentUser => _user;
  int? get currentUserId => _user?.id;
  bool get isLoggedIn => _user != null;

  /// Perubahan sesi berikutnya (tanpa nilai awal).
  Stream<User?> get changes => _changes.stream;

  /// Aliran user aktif, dimulai dari user saat ini.
  Stream<User?> watchUser() async* {
    yield _user;
    yield* _changes.stream;
  }

  /// Jalankan query untuk user aktif dan ganti otomatis saat sesi berubah.
  Stream<T> watchForUser<T>(Stream<T> Function(int userId) query, T empty) {
    late StreamController<T> controller;
    StreamSubscription<User?>? userSub;
    StreamSubscription<T>? dataSub;
    controller = StreamController<T>(
      onListen: () {
        userSub = watchUser().listen((user) {
          dataSub?.cancel();
          if (user == null) {
            controller.add(empty);
            return;
          }
          dataSub = query(user.id)
              .listen(controller.add, onError: controller.addError);
        });
      },
      onCancel: () async {
        await dataSub?.cancel();
        await userSub?.cancel();
      },
    );
    return controller.stream;
  }

  void signIn(User user) {
    _user = user;
    _changes.add(user);
  }

  void signOut() {
    _user = null;
    _changes.add(null);
  }
}
