import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/params/app_params.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../data/providers.dart';
import '../../../features/auth/viewmodel/auth_viewmodel.dart';

class SplashView extends ConsumerStatefulWidget {
  const SplashView({super.key});

  @override
  ConsumerState<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends ConsumerState<SplashView> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1200), _openNextScreen);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _openNextScreen() {
    if (!mounted) return;
    final repository = ref.read(settingsRepositoryProvider);
    final user = ref.read(authControllerProvider).user;
    if (user == null) {
      context.go('/cover');
      return;
    }
    if (!repository.onboardingDone) {
      context.go('/onboarding/1');
      return;
    }
    if (!repository.setupComplete) {
      context.go('/setup/1');
      return;
    }
    context.go('/beranda');
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: AppColors.primary,
        systemNavigationBarDividerColor: AppColors.primary,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: SafeArea(
          child: Stack(
            children: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.screen),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AppLogo(),
                      const SizedBox(height: AppSpacing.xl),
                      Text(
                        AppParams.appName,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.brand,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        AppParams.tagline,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.brandTagline,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: AppSpacing.screen,
                right: AppSpacing.screen,
                bottom: AppSpacing.xxxl,
                child: Text(
                  AppParams.privacyNote,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.splashFootnote,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
