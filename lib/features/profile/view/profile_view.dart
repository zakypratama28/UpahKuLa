import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/widgets/adaptive_button.dart';
import '../../auth/viewmodel/auth_viewmodel.dart';
import '../../setup/viewmodel/setup_viewmodel.dart';
import '../viewmodel/profile_viewmodel.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthViewModel, ProfileViewModel>(
      builder: (context, auth, profileVM, _) {
        final user = auth.user;
        final profile = profileVM.payProfile;
        final cycle = profileVM.currentCycle;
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
                const Text('Akun', style: AppTextStyles.screenTitle),
                const SizedBox(height: AppSpacing.md),
                _UserCard(
                  initial: initial,
                  name: user?.name ?? 'Pengguna',
                  email: user?.email ?? '-',
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadii.card),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      _InfoRow(
                        label: 'Gaji bulanan',
                        value: formatRupiah(profile?.salary ?? 0),
                      ),
                      _InfoRow(
                        label: 'Gajian berikutnya',
                        value: cycle == null
                            ? '-'
                            : formatTanggalSingkat(cycle.nextPayday),
                        showDivider: true,
                      ),
                      _InfoRow(
                        label: 'Tabungan',
                        value: '${profile?.savingsPercent ?? 0}%',
                        showDivider: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _MenuCard(
                  children: [
                    _MenuRow(
                      icon: Icons.payments_outlined,
                      title: 'Ubah data gaji',
                      onTap: () {
                        context.read<SetupViewModel>().reset();
                        context.push('/setup/1?ubah=1');
                      },
                    ),
                    _MenuRow(
                      icon: Icons.calendar_month_outlined,
                      title: 'Kelola tagihan',
                      onTap: () => context.go('/tagihan'),
                    ),
                    _MenuRow(
                      icon: Icons.settings_outlined,
                      title: 'Pengaturan',
                      onTap: () => context.push('/pengaturan'),
                    ),
                    _MenuRow(
                      icon: Icons.gavel_outlined,
                      title: 'Hak saat ditagih',
                      onTap: () => context.push('/panduan'),
                    ),
                    _MenuRow(
                      icon: Icons.logout_rounded,
                      title: 'Keluar',
                      danger: true,
                      onTap: () => _confirmLogout(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.xs,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Keluar dari UpahKu?', style: AppTextStyles.sheetTitle),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Catatan dan tagihanmu tetap tersimpan di perangkat ini. '
              'Kamu perlu masuk lagi dengan kata sandi untuk membukanya.',
              style: AppTextStyles.body,
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Batal'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AdaptiveButton(
                    label: 'Ya, keluar',
                    destructive: true,
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final auth = context.read<AuthViewModel>();
    await auth.logout();
    if (!context.mounted) return;
    context.go('/masuk');
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({
    required this.initial,
    required this.name,
    required this.email,
  });

  final String initial;
  final String name;
  final String email;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm + AppSpacing.xxs),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: AppSizes.avatarLarge,
            height: AppSizes.avatarLarge,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: Text(
              initial,
              style: AppTextStyles.onboardingHeadline.copyWith(
                color: AppColors.onPrimary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppTextStyles.cardTitle),
                const SizedBox(height: AppSpacing.xxs / 2),
                Text(email, style: AppTextStyles.small),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.showDivider = false,
  });

  final String label;
  final String value;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(top: BorderSide(color: AppColors.borderSoft))
            : null,
      ),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text(label, style: AppTextStyles.bodyMuted)),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            flex: 2,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppTextStyles.amount,
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          for (var index = 0; index < children.length; index++)
            Container(
              decoration: BoxDecoration(
                border: index > 0
                    ? const Border(top: BorderSide(color: AppColors.borderSoft))
                    : null,
              ),
              child: children[index],
            ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.danger : AppColors.textBody;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            Icon(icon, size: AppSizes.icon, color: color),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.bodyStrong.copyWith(color: color),
              ),
            ),
            if (!danger)
              const Icon(
                Icons.chevron_right_rounded,
                size: AppSizes.iconSmall,
                color: AppColors.textFaint,
              ),
          ],
        ),
      ),
    );
  }
}
