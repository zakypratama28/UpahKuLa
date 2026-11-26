import '../../domain/models/user.dart';

/// Singleton: satu sumber status masuk/keluar untuk seluruh aplikasi.
class SessionManager {
  SessionManager._();

  static final SessionManager instance = SessionManager._();

  User? _user;

  User? get currentUser => _user;

  bool get isLoggedIn => _user != null;

  void signIn(User user) {
    _user = user;
  }

  void signOut() {
    _user = null;
  }
}
