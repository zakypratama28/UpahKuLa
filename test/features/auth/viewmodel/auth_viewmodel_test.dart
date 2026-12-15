import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/core/session/session_manager.dart';
import 'package:upahku/features/auth/viewmodel/auth_viewmodel.dart';

import '../../../support/fake_repositories.dart';

void main() {
  // SessionManager adalah Singleton, jadi sesi harus bersih antar test.
  setUp(() => SessionManager.instance.signOut());
  tearDown(() => SessionManager.instance.signOut());

  test('reset kata sandi lokal memakai email akun di perangkat', () async {
    // Arrange
    final repository = FakeAuthRepository();
    final controller = AuthViewModel(repository);

    // Act
    final ok = await controller.resetPassword(
      email: 'dimas@email.com',
      newPassword: 'sandi-baru',
    );

    // Assert
    expect(ok, isTrue);
    expect(controller.user?.email, 'dimas@email.com');
    expect(repository.currentUserValue?.email, 'dimas@email.com');
  });

  test('register berhasil menyimpan pengguna aktif ke sesi', () async {
    // Arrange
    final repository = FakeAuthRepository();
    final controller = AuthViewModel(repository);
    var notified = 0;
    controller.addListener(() => notified++);

    // Act
    final ok = await controller.register(
      name: 'Dimas',
      email: 'dimas@email.com',
      password: 'rahasia123',
    );

    // Assert
    expect(ok, isTrue);
    expect(controller.user?.name, 'Dimas');
    expect(controller.user?.email, 'dimas@email.com');
    expect(repository.currentUserValue?.email, 'dimas@email.com');
    expect(controller.error, isNull);
    expect(controller.loading, isFalse);
    expect(notified, greaterThan(0));
  });

  test('register gagal menampilkan pesan galat tanpa prefix Bad state', () async {
    // Arrange
    final repository = FakeAuthRepository(
      registerError: 'Email sudah terdaftar.',
    );
    final controller = AuthViewModel(repository);

    // Act
    final ok = await controller.register(
      name: 'Dimas',
      email: 'dimas@email.com',
      password: 'rahasia123',
    );

    // Assert
    expect(ok, isFalse);
    expect(controller.error, 'Email sudah terdaftar.');
    expect(controller.user, isNull);
    expect(controller.loading, isFalse);
  });
}
