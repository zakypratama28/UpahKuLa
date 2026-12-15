import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/app/theme/app_theme.dart';
import 'package:upahku/domain/models/pay_profile.dart';
import 'package:upahku/features/setup/view/setup_view.dart';

import '../../../support/fake_repositories.dart';
import '../../../support/test_harness.dart';

void main() {
  testWidgets('setup memperbarui pratinjau Uang Aman Harian saat diisi', (
    tester,
  ) async {
    // Arrange: layar sempit dengan teks diperbesar, tanpa data gaji tersimpan.
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final repository = FakeSettingsRepository();
    final harness = await TestHarness.create(
      now: DateTime(2026, 11, 25),
      settings: repository,
    );
    await tester.pumpWidget(
      testScreen(harness, const SetupView(), theme: AppTheme.light),
    );
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(2));

    // Act: isi gaji Rp5.357.982 dan tanggal gajian 25.
    await tester.enterText(fields.at(0), '5357982');
    await tester.enterText(fields.at(1), '25');
    await tester.pumpAndSettle();

    // Assert: pratinjau menjadi (5.357.982 - 10%) / 30 = Rp160.739.
    expect(tester.takeException(), isNull);
    expect(find.text('Rp160.739'), findsOneWidget);
    await tester.ensureVisible(find.text('Lanjut'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('setup mengubah biaya tetap lewat bottom sheet', (tester) async {
    // Arrange: buka langkah 2 mode ubah dengan gaji yang sudah tersimpan.
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = FakeSettingsRepository(
      payProfile: const PayProfile(
        salary: 5357982,
        payday: 25,
        savingsPercent: 10,
      ),
    );
    final harness = await TestHarness.create(
      now: DateTime(2026, 11, 25),
      settings: repository,
    );
    await tester.pumpWidget(
      testScreen(
        harness,
        const SetupView(step: 2, editMode: true),
        theme: AppTheme.light,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kos'));
    await tester.pumpAndSettle();

    expect(find.text('Ubah biaya tetap'), findsOneWidget);
    final sheetFields = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(TextField),
    );
    expect(sheetFields, findsNWidgets(2));

    // Act: ubah biaya Kos menjadi Rp1.800.000 lalu simpan.
    await tester.enterText(sheetFields.at(1), '1800000');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    // Assert: total biaya dan pratinjau Uang Aman ikut diperbarui.
    expect(tester.takeException(), isNull);
    expect(find.text('Rp1.800.000'), findsOneWidget);
    expect(find.text('Rp100.739'), findsOneWidget);
  });
}
