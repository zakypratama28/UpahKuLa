import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/params/app_params.dart';
import '../../../core/widgets/app_logo.dart';
import '../../auth/viewmodel/auth_viewmodel.dart';
import '../../profile/viewmodel/profile_viewmodel.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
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
    final profile = context.read<ProfileViewModel>();
    final user = context.read<AuthViewModel>().user;
    if (user == null) {
      context.go('/cover');
      return;
    }
    if (!profile.onboardingDone) {
      context.go('/onboarding/1');
      return;
    }
    if (!profile.setupComplete) {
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
