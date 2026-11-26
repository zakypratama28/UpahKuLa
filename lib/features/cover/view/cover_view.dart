import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';

class CoverView extends StatelessWidget {
  const CoverView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              right: -AppSizes.coverOrbOffset,
              top: -AppSizes.coverOrbOffset,
              child: Container(
                width: AppSizes.coverOrbLarge,
                height: AppSizes.coverOrbLarge,
                decoration: BoxDecoration(
                  color: AppColors.primaryTile.withValues(alpha: 0.55),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              left: -AppSizes.coverOrbOffset - AppSpacing.lg,
              bottom: AppSizes.coverOrbOffset + AppSpacing.xxl,
              child: Container(
                width: AppSizes.coverOrbSmall,
                height: AppSizes.coverOrbSmall,
                decoration: BoxDecoration(
                  color: AppColors.primaryDark.withValues(alpha: 0.7),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                0,
                AppSpacing.xl,
                AppSpacing.xxxl,
              ),
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: AppSizes.coverMark,
                            height: AppSizes.coverMark,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(
                                AppRadii.logo,
                              ),
                            ),
                            child: const Icon(
                              Icons.verified_user_rounded,
                              color: AppColors.primary,
                              size: AppSizes.coverIcon,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          const Text('UpahKu', style: AppTextStyles.coverTitle),
                          const SizedBox(height: AppSpacing.xs),
                          const Text(
                            'Gajimu, sampai gajian.',
                            style: AppTextStyles.coverTagline,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Text(
                    'Tahu berapa yang aman dipakai hari ini, dan cek pinjaman '
                    'sebelum terlanjur.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.coverBody,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    height: AppSizes.button,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.surface,
                        foregroundColor: AppColors.primaryDark,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadii.button),
                        ),
                      ),
                      onPressed: () => context.go('/onboarding/1'),
                      child: const Text('Mulai'),
                    ),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.onPrimary,
                      minimumSize: const Size.fromHeight(AppSizes.buttonSmall),
                      textStyle: AppTextStyles.buttonSmall.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onPressed: () => context.go('/masuk'),
                    child: const Text('Sudah punya akun? Masuk'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
