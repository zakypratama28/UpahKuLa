import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/db/app_database.dart';
import '../../domain/models/user.dart';
import 'auth_repository.dart';

class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository({required this.database, required this.preferences});

  final AppDatabase database;
  final SharedPreferences preferences;

  static const _currentUserIdKey = 'upahku_current_user_id';

  @override
  Future<User?> currentUser() async {
    final id = preferences.getInt(_currentUserIdKey);
    if (id == null) return null;
    final row = await database.findUserById(id);
    if (row == null) {
      await preferences.remove(_currentUserIdKey);
      return null;
    }
    return User(id: row.id, name: row.name, email: row.email);
  }

  @override
  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final existing = await database.findUserByEmail(normalizedEmail);
    if (existing != null) {
      throw StateError('Email sudah terdaftar.');
    }
    final salt = _generateSalt();
    final hash = _hashPassword(password, salt);
    final id = await database.insertUser(
      UsersCompanion.insert(
        name: name.trim(),
        email: normalizedEmail,
        passwordHash: hash,
        salt: salt,
        createdAt: DateTime.now(),
      ),
    );
    await preferences.setInt(_currentUserIdKey, id);
    return User(id: id, name: name.trim(), email: normalizedEmail);
  }

  @override
  Future<User> login({required String email, required String password}) async {
    final normalizedEmail = email.trim().toLowerCase();
    final row = await database.findUserByEmail(normalizedEmail);
    if (row == null) {
      throw StateError('Email atau kata sandi belum cocok.');
    }
    final hash = _hashPassword(password, row.salt);
    if (hash != row.passwordHash) {
      throw StateError('Email atau kata sandi belum cocok.');
    }
    await preferences.setInt(_currentUserIdKey, row.id);
    return User(id: row.id, name: row.name, email: row.email);
  }

  @override
  Future<User> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final row = await database.findUserByEmail(normalizedEmail);
    if (row == null) {
      throw StateError('Akun dengan email itu tidak ada di perangkat ini.');
    }
    final salt = _generateSalt();
    final hash = _hashPassword(newPassword, salt);
    await database.updateUserPassword(row.id, hash, salt);
    await preferences.setInt(_currentUserIdKey, row.id);
    return User(id: row.id, name: row.name, email: row.email);
  }

  @override
  Future<void> logout() async {
    await preferences.remove(_currentUserIdKey);
  }

  String _generateSalt() {
    final random = Random.secure();
    final bytes = Uint8List.fromList(
      List<int>.generate(16, (_) => random.nextInt(256)),
    );
    return base64Url.encode(bytes);
  }

  String _hashPassword(String password, String salt) {
    List<int> bytes = utf8.encode('$salt:$password');
    for (var i = 0; i < 10000; i++) {
      bytes = sha256.convert(bytes).bytes;
    }
    return sha256.convert(bytes).toString();
  }
}
