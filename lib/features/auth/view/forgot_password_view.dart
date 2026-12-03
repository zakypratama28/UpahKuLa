import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/widgets/app_layout.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../auth/viewmodel/auth_viewmodel.dart';
import '../../profile/viewmodel/profile_viewmodel.dart';

class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({super.key});

  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
  bool _working = false;

  Future<void> _resetAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus data dan buat akun baru?'),
        content: const Text(
          'Semua catatan, tagihan, dan pengaturan di perangkat ini akan '
          'dihapus permanen. Tindakan ini tidak bisa dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: AppColors.dangerStrong,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus dan lanjut'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _working = true);
    final auth = context.read<AuthViewModel>();
    final profile = context.read<ProfileViewModel>();
    await auth.logout();
    await profile.resetDevice();
    if (!mounted) return;
    context.go('/daftar');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          children: [
            AppPageHeader(
              title: 'Lupa kata sandi?',
              onBack: () => context.go('/masuk'),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Akunmu tersimpan hanya di perangkat ini, jadi kata sandi '
              'tidak bisa dikirim lewat email.',
              style: AppTextStyles.body,
            ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.warningBg,
                borderRadius: BorderRadius.circular(AppRadii.card),
                border: Border.all(color: AppColors.warningBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Satu-satunya cara: atur ulang akun',
                    style: AppTextStyles.sectionTitle.copyWith(
                      color: AppColors.warningDeep,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    'Semua catatan, tagihan, dan pengaturan di perangkat ini '
                    'akan dihapus. Setelah itu kamu bisa membuat akun baru.',
                    style: AppTextStyles.warning,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: 'Hapus data dan buat akun baru',
              isLoading: _working,
              onPressed: _resetAccount,
            ),
            const SizedBox(height: AppSpacing.xs),
            SecondaryButton(
              label: 'Coba masuk lagi',
              onPressed: () => context.go('/masuk'),
            ),
          ],
        ),
      ),
    );
  }
}
