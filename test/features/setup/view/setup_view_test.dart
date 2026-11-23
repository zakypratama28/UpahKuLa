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
    expect(fields, findsNWidgets(5));

    await tester.enterText(fields.at(0), '5357982');
    await tester.enterText(fields.at(1), '25');
    await tester.enterText(fields.at(2), '1800000');
    await tester.enterText(fields.at(3), '500000');
    await tester.enterText(fields.at(4), '300000');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Rp74.073'), findsOneWidget);
    expect(find.text('Dihitung untuk 30 hari sampai gajian.'), findsOneWidget);

    await tester.ensureVisible(find.text('Rp74.073'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
