import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/app/theme/app_theme.dart';
import 'package:upahku/data/providers.dart';
import 'package:upahku/features/setup/view/setup_view.dart';

import '../../../support/fake_repositories.dart';

void main() {
  testWidgets('setup memperbarui pratinjau Uang Aman Harian saat diisi', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final repository = FakeSettingsRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(repository),
          nowProvider.overrideWithValue(() => DateTime(2026, 11, 25)),
        ],
        child: MaterialApp(theme: AppTheme.light, home: const SetupView()),
      ),
    );
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(2));

    await tester.enterText(fields.at(0), '5357982');
    await tester.enterText(fields.at(1), '25');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Rp160.739'), findsOneWidget);
    await tester.ensureVisible(find.text('Lanjut'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('setup mengubah biaya tetap lewat bottom sheet', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = FakeSettingsRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(repository),
          nowProvider.overrideWithValue(() => DateTime(2026, 11, 25)),
        ],
        child: MaterialApp(theme: AppTheme.light, home: const SetupView()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), '5357982');
    await tester.enterText(find.byType(TextField).at(1), '25');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kos'));
    await tester.pumpAndSettle();

    expect(find.text('Ubah biaya tetap'), findsOneWidget);
    final sheetFields = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(TextField),
    );
    expect(sheetFields, findsNWidgets(2));
    await tester.enterText(sheetFields.at(1), '1800000');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Rp1.800.000'), findsOneWidget);
    expect(find.text('Rp100.739'), findsOneWidget);
  });
}
