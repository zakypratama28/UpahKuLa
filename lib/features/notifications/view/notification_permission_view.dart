import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/widgets/primary_button.dart';
import '../viewmodel/notifications_viewmodel.dart';

class NotificationPermissionView extends ConsumerStatefulWidget {
  const NotificationPermissionView({super.key});

  @override
  ConsumerState<NotificationPermissionView> createState() =>
      _NotificationPermissionViewState();
}

class _NotificationPermissionViewState
    extends ConsumerState<NotificationPermissionView> {
  bool _asking = false;

  Future<void> _allow() async {
    setState(() => _asking = true);
    await ref
        .read(notificationSettingsProvider.notifier)
        .requestPermission();
    if (!mounted) return;
    context.go('/home');
  }

  Future<void> _skip() async {
    await ref.read(notificationSettingsProvider.notifier).skipPermission();
    if (!mounted) return;
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              Container(
                width: AppSizes.emptyIcon,
                height: AppSizes.emptyIcon,
                decoration: const BoxDecoration(
                  color: AppColors.primarySoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.notifications_active_outlined,
                  color: AppColors.primary,
                  size: AppSizes.iconLarge,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const Text(
                'Izinkan pengingat',
                style: AppTextStyles.onboardingHeadline,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Notifikasi dijadwalkan di HP-mu, tanpa server dan tanpa '
                'internet.',
                style: AppTextStyles.body,
              ),
              const SizedBox(height: AppSpacing.lg),
              const _PermissionItem(
                icon: Icons.calendar_month_rounded,
                text: 'Tagihan jatuh tempo (H-3 dan H-1)',
              ),
              const SizedBox(height: AppSpacing.sm),
              const _PermissionItem(
                icon: Icons.warning_amber_rounded,
                text: 'Peringatan uang akan habis',
              ),
              const SizedBox(height: AppSpacing.sm),
              const _PermissionItem(
                icon: Icons.edit_note_rounded,
                text: 'Maksimal satu pengingat belanja per hari',
              ),
              const Spacer(),
              PrimaryButton(
                label: 'Izinkan notifikasi',
                isLoading: _asking,
                onPressed: _allow,
              ),
              const SizedBox(height: AppSpacing.xs),
              Center(
                child: TextButton(
                  onPressed: _asking ? null : _skip,
                  child: const Text('Nanti saja'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PermissionItem extends StatelessWidget {
  const _PermissionItem({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primaryDark, size: AppSizes.icon),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(text, style: AppTextStyles.bodyStrong)),
      ],
    );
  }
}
