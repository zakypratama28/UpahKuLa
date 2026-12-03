import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/features/auth/viewmodel/auth_viewmodel.dart';

import '../../../support/fake_repositories.dart';

void main() {
  test('reset kata sandi lokal memakai email akun di perangkat', () async {
    final repository = FakeAuthRepository();
    final controller = AuthViewModel(repository);

    final ok = await controller.resetPassword(
      email: 'dimas@email.com',
      newPassword: 'sandi-baru',
    );

    expect(ok, isTrue);
    expect(controller.user?.email, 'dimas@email.com');
    expect(repository.currentUserValue?.email, 'dimas@email.com');
  });
}
