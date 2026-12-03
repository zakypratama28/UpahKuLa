import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../core/session/session_manager.dart';
import '../../../data/providers.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../domain/models/user.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._repository);

  final AuthRepository _repository;
  final SessionManager _session = SessionManager.instance;

  User? get user => _session.currentUser;

  bool _loading = false;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  Future<void> loadCurrentUser() async {
    _loading = true;
    notifyListeners();
    final user = await _repository.currentUser();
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
        await _repository.register(
          name: name,
          email: email,
          password: password,
        ),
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
        await _repository.login(email: email, password: password),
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
        await _repository.resetPassword(email: email, newPassword: newPassword),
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
    await _repository.logout();
    _session.signOut();
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

/// Alias sementara agar kode Riverpod yang belum dimigrasi tetap compile.
typedef AuthController = AuthViewModel;

final authControllerProvider = ChangeNotifierProvider<AuthViewModel>(
  (ref) => AuthViewModel(ref.watch(authRepositoryProvider)),
);
