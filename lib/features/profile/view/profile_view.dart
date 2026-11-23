import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/widgets/primary_button.dart';
import '../../auth/viewmodel/auth_viewmodel.dart';

class ProfileView extends ConsumerWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final initial = user == null || user.name.isEmpty
        ? 'U'
        : user.name[0].toUpperCase();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          children: [
            Text('Profil', style: AppTextStyles.screenTitle),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadii.card),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(AppRadii.logo),
                    ),
                    child: Text(
                      initial,
                      style: AppTextStyles.screenTitle.copyWith(
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? 'Pengguna UpahKu',
                          style: AppTextStyles.cardHeading,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user?.email ?? 'Akun lokal',
                          style: AppTextStyles.bodyMuted,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          'Akun hanya tersimpan di perangkat ini.',
                          style: AppTextStyles.small,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _MenuTile(
              icon: Icons.tune_rounded,
              label: 'Pengaturan',
              onTap: () => context.push('/settings'),
            ),
            _MenuTile(
              icon: Icons.verified_user_rounded,
              label: 'Cek legalitas pinjaman',
              onTap: () => context.push('/legality'),
            ),
            _MenuTile(
              icon: Icons.info_outline_rounded,
              label: 'Tentang UpahKu',
              onTap: () => showAboutDialog(
                context: context,
                applicationName: 'UpahKu',
                applicationVersion: 'MVP 0.1',
                children: const [
                  Text(
                    'Batas belanja harian, pengingat tagihan, dan cek pinjol '
                    'dalam satu aplikasi. Data keuangan disimpan di perangkat.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: 'Keluar',
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Keluar dari akun?'),
                    content: const Text(
                      'Data keuangan tetap tersimpan di perangkat. Kamu bisa '
                      'masuk lagi kapan saja.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text('Batal'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: const Text('Keluar'),
                      ),
                    ],
                  ),
                );
                if (confirmed != true) return;
                await ref.read(authControllerProvider).logout();
                if (!context.mounted) return;
                context.go('/cover');
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
          side: const BorderSide(color: AppColors.border),
        ),
        tileColor: AppColors.surface,
        leading: Icon(icon, color: AppColors.primary),
        title: Text(label, style: AppTextStyles.bodyStrong),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}
