import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upahku/app/theme/app_theme.dart';
import 'package:upahku/core/widgets/app_bottom_nav.dart';

void main() {
  testWidgets('navigasi bawah memakai Beranda, Riwayat, Tagihan, Akun', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    var selected = 0;
    var added = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          bottomNavigationBar: AppBottomNav(
            currentIndex: 0,
            onSelect: (index) => selected = index,
            onAdd: () => added = true,
          ),
        ),
      ),
    );

    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Riwayat'), findsOneWidget);
    expect(find.text('Tagihan'), findsOneWidget);
    expect(find.text('Akun'), findsOneWidget);
    expect(find.text('Profil'), findsNothing);
    expect(find.text('Cek pinjol'), findsNothing);

    await tester.tap(find.text('Tagihan'));
    expect(selected, 2);
    await tester.tap(find.byIcon(Icons.add_rounded));
    expect(added, isTrue);
    expect(tester.takeException(), isNull);
  });
}
