import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'router.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

class UpahKuApp extends ConsumerWidget {
  const UpahKuApp({super.key, this.router});

  /// Router dari `MultiProvider` untuk produksi. Bila null, dipakai router
  /// Riverpod lama selama masa transisi.
  final GoRouter? router;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: AppColors.surface,
        systemNavigationBarDividerColor: AppColors.border,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: MaterialApp.router(
        title: 'UpahKu',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: router ?? ref.watch(routerProvider),
        locale: const Locale('id'),
        supportedLocales: const [Locale('id')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
      ),
    );
  }
}
