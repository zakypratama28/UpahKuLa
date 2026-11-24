import '../../domain/models/user.dart';

abstract class AuthRepository {
  Future<User?> currentUser();

  Future<User> register({
    required String name,
    required String email,
    required String password,
  });

  Future<User> login({required String email, required String password});

  Future<User> resetPassword({
    required String email,
    required String newPassword,
  });

  Future<void> logout();
}
