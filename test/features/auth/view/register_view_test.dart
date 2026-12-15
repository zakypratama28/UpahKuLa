import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:upahku/app/theme/app_theme.dart';
import 'package:upahku/core/session/session_manager.dart';
import 'package:upahku/features/auth/view/register_view.dart';

import '../../../support/fake_repositories.dart';
import '../../../support/test_harness.dart';

Future<TestHarness> _pumpRegister(
  WidgetTester tester, {
  FakeAuthRepository? auth,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final harness = await TestHarness.create(auth: auth);
  final router = GoRouter(
    initialLocation: '/daftar',
    routes: [
      GoRoute(path: '/daftar', builder: (_, _) => const RegisterView()),
      GoRoute(
        path: '/setup/:step',
        builder: (_, _) => const Text('Layar setup'),
      ),
      GoRoute(path: '/cover', builder: (_, _) => const Text('Layar cover')),
      GoRoute(path: '/masuk', builder: (_, _) => const Text('Layar masuk')),
    ],
  );
  await tester.pumpWidget(
    harness.wrap(
      MaterialApp.router(routerConfig: router, theme: AppTheme.light),
    ),
  );
  await tester.pumpAndSettle();
  return harness;
}

Future<void> _enter(WidgetTester tester, int fieldIndex, String value) async {
  await tester.enterText(find.byType(TextField).at(fieldIndex), value);
  await tester.pump();
}

Future<void> _fillValidForm(WidgetTester tester) async {
  await _enter(tester, 0, 'Dimas');
  await _enter(tester, 1, 'dimas@email.com');
  await _enter(tester, 2, 'rahasia123');
  await _enter(tester, 3, 'rahasia123');
}

Future<void> _tapDaftar(WidgetTester tester) async {
  final button = find.text('Daftar');
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> _checkConsent(WidgetTester tester) async {
  final checkbox = find.byType(Checkbox);
  await tester.ensureVisible(checkbox);
  await tester.pumpAndSettle();
  await tester.tap(checkbox);
  await tester.pump();
}

void main() {
  setUp(() => SessionManager.instance.signOut());
  tearDown(() => SessionManager.instance.signOut());

  testWidgets('daftar dengan form kosong menampilkan pesan validasi', (
    tester,
  ) async {
    // Arrange
    await _pumpRegister(tester);

    // Act
    await _tapDaftar(tester);

    // Assert
    expect(find.text('Nama wajib diisi.'), findsOneWidget);
    expect(find.text('Email wajib diisi.'), findsOneWidget);
    expect(find.text('Kata sandi minimal 8 karakter.'), findsOneWidget);
    expect(find.text('Centang persetujuan untuk melanjutkan.'), findsOneWidget);
  });

  testWidgets('daftar menolak format email yang belum lengkap', (tester) async {
    // Arrange
    await _pumpRegister(tester);
    await _enter(tester, 0, 'Dimas');
    await _enter(tester, 1, 'dimas@');
    await _enter(tester, 2, 'rahasia123');
    await _enter(tester, 3, 'rahasia123');

    // Act
    await _tapDaftar(tester);

    // Assert
    expect(
      find.text('Format email belum lengkap, contoh: nama@email.com'),
      findsOneWidget,
    );
  });

  testWidgets('indikator kekuatan kata sandi mengikuti isian', (tester) async {
    // Arrange
    await _pumpRegister(tester);
    final password = find.byType(TextField).at(2);
    expect(find.text('Minimal 8 karakter.'), findsOneWidget);

    // Act
    await tester.enterText(password, 'abc');
    await tester.pump();

    // Assert
    expect(
      find.text('Kekuatan: lemah. Minimal 8 karakter.'),
      findsOneWidget,
    );

    // Act
    await tester.enterText(password, 'abcdefgh');
    await tester.pump();

    // Assert
    expect(
      find.text('Kekuatan: cukup. Tambahkan angka atau huruf.'),
      findsOneWidget,
    );

    // Act
    await tester.enterText(password, 'abc12345');
    await tester.pump();

    // Assert
    expect(find.text('Kekuatan: kuat.'), findsOneWidget);
  });

  testWidgets('daftar menolak konfirmasi kata sandi yang berbeda', (
    tester,
  ) async {
    // Arrange
    await _pumpRegister(tester);
    await _enter(tester, 0, 'Dimas');
    await _enter(tester, 1, 'dimas@email.com');
    await _enter(tester, 2, 'rahasia123');
    await _enter(tester, 3, 'rahasia124');

    // Act
    await _tapDaftar(tester);

    // Assert
    expect(find.text('Ulangi kata sandi dengan benar.'), findsOneWidget);
  });

  testWidgets('daftar mewajibkan centang persetujuan', (tester) async {
    // Arrange
    final harness = await _pumpRegister(tester);
    await _fillValidForm(tester);

    // Act
    await _tapDaftar(tester);

    // Assert
    expect(find.text('Centang persetujuan untuk melanjutkan.'), findsOneWidget);
    expect(find.text('Buat akun'), findsOneWidget);
    expect(harness.auth.user, isNull);
  });

  testWidgets('daftar valid berpindah ke layar setup', (tester) async {
    // Arrange
    final harness = await _pumpRegister(tester);
    await _fillValidForm(tester);
    await _checkConsent(tester);
    expect(harness.auth.user, isNull);

    // Act
    await _tapDaftar(tester);

    // Assert
    expect(harness.auth.user?.name, 'Dimas');
    expect(harness.auth.user?.email, 'dimas@email.com');
    expect(find.text('Layar setup'), findsOneWidget);
  });

  testWidgets('daftar menampilkan galat ViewModel saat email sudah terdaftar', (
    tester,
  ) async {
    // Arrange
    final harness = await _pumpRegister(
      tester,
      auth: FakeAuthRepository(registerError: 'Email sudah terdaftar.'),
    );
    await _fillValidForm(tester);
    await _checkConsent(tester);

    // Act
    await _tapDaftar(tester);

    // Assert
    expect(find.text('Email sudah terdaftar.'), findsOneWidget);
    expect(find.text('Buat akun'), findsOneWidget);
    expect(harness.auth.user, isNull);
  });
}
