import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/params/app_params.dart';
import '../../../core/widgets/adaptive_switch.dart';
import '../../../core/widgets/app_layout.dart';
import '../../home/viewmodel/home_viewmodel.dart';
import '../../notifications/viewmodel/notifications_viewmodel.dart';
import '../../profile/viewmodel/profile_actions_viewmodel.dart';

class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(notificationSettingsProvider);
    final controller = ref.read(notificationSettingsProvider.notifier);
    final profileState = ref.watch(profileActionsProvider);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          children: [
            AppPageHeader(title: 'Pengaturan', onBack: () => context.pop()),
            const SizedBox(height: AppSpacing.sm),
            const SectionLabel('Notifikasi'),
            const SizedBox(height: AppSpacing.xs),
            _Card(
              children: [
                _SwitchRow(
                  title: 'Pengingat tagihan',
                  subtitle: 'H-3 dan H-1 sebelum jatuh tempo',
                  value: settings.billRemindersEnabled,
                  onChanged: controller.toggleBillReminders,
                ),
                _SwitchRow(
                  title: 'Peringatan dini',
                  subtitle: 'Saat uang diperkirakan habis',
                  value: settings.warningEnabled,
                  onChanged: controller.toggleWarning,
                ),
                _SwitchRow(
                  title: 'Pengingat catat harian',
                  subtitle:
                      'Setiap pukul '
                      '${AppParams.dailyReminderHour.toString().padLeft(2, '0')}.00',
                  value: settings.dailyReminderEnabled,
                  onChanged: controller.toggleDailyReminder,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            const SectionLabel('Parameter resmi'),
            const SizedBox(height: AppSpacing.xs),
            const _Card(
              children: [
                _InfoRow(label: 'UMK acuan', value: AppParams.umkLabel),
                _InfoRow(
                  label: 'Kontak OJK',
                  value:
                      '${AppParams.ojkPhoneDisplay} / '
                      '${AppParams.ojkWhatsappDisplay}',
                ),
                _InfoRow(
                  label: 'Terakhir diperbarui',
                  value: AppParams.panduanDiperbarui,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            const SectionLabel('Data'),
            const SizedBox(height: AppSpacing.xs),
            _Card(
              children: [
                const _InfoRow(
                  label: 'Data tersimpan di perangkat ini',
                  value: 'Tidak dikirim ke server',
                ),
                _ActionRow(
                  title: 'Hapus semua data',
                  danger: true,
                  onTap: profileState.isClearing
                      ? null
                      : () => _confirmDelete(context, ref),
                ),
              ],
            ),
            if (profileState.error != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                profileState.error!,
                style: AppTextStyles.small.copyWith(color: AppColors.danger),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Text(
              'UpahKu versi ${AppParams.appVersion}',
              textAlign: TextAlign.center,
              style: AppTextStyles.small,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus semua data?'),
        content: const Text(
          'Catatan, tagihan, biaya tetap, dan profil gaji akan dihapus. '
          'Akun tetap bisa dipakai, tetapi data keuangan tidak bisa '
          'dikembalikan.',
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
            child: const Text('Hapus semua'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final ok = await ref
        .read(profileActionsProvider.notifier)
        .clearFinancialData();
    if (!ok || !context.mounted) return;
    context.read<HomeViewModel>().refresh();
    context.go('/setup/1');
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.children});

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

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xxs,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.bodyStrong),
                Text(subtitle, style: AppTextStyles.small),
              ],
            ),
          ),
          AdaptiveSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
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
              style: AppTextStyles.bodyStrong,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.title,
    required this.onTap,
    this.danger = false,
  });

  final String title;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.bodyStrong.copyWith(
                  color: danger ? AppColors.danger : null,
                ),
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
