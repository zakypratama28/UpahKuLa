import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../core/session/session_manager.dart';
import '../../../data/providers.dart';
import '../../../domain/models/user.dart';

class AuthController extends ChangeNotifier {
  AuthController(this._ref);

  final Ref _ref;
  final SessionManager _session = SessionManager.instance;

  User? get user => _session.currentUser;

  bool _loading = false;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  Future<void> loadCurrentUser() async {
    _loading = true;
    notifyListeners();
    final user = await _ref.read(authRepositoryProvider).currentUser();
    if (user != null) {
      _session.signIn(user);
    } else {
      _session.signOut();
    }
    _loading = false;
    notifyListeners();
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _session.signIn(
        await _ref
            .read(authRepositoryProvider)
            .register(name: name, email: email, password: password),
      );
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('StateError: ', '');
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login({required String email, required String password}) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _session.signIn(
        await _ref
            .read(authRepositoryProvider)
            .login(email: email, password: password),
      );
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('StateError: ', '');
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _session.signIn(
        await _ref
            .read(authRepositoryProvider)
            .resetPassword(email: email, newPassword: newPassword),
      );
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('StateError: ', '');
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _ref.read(authRepositoryProvider).logout();
    _session.signOut();
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

final authControllerProvider = ChangeNotifierProvider<AuthController>(
  (ref) => AuthController(ref),
);
