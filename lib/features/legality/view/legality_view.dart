import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/params/app_params.dart';
import '../../../core/widgets/app_layout.dart';
import '../../settings/viewmodel/settings_viewmodel.dart';

class LegalityView extends StatelessWidget {
  const LegalityView({super.key});

  Future<void> _open(BuildContext context, String url) async {
    final messenger = ScaffoldMessenger.of(context);
    void showFailure() {
      messenger.showSnackBar(
        const SnackBar(content: Text('Tautan tidak bisa dibuka. Coba lagi.')),
      );
    }

    try {
      final opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!opened && context.mounted) showFailure();
    } on Object {
      if (context.mounted) showFailure();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsViewModel>(
      builder: (context, settings, _) {
        final parameter = settings.parameter;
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
                AppPageHeader(
                  title: 'Cek Legalitas',
                  onBack: () => context.pop(),
                ),
                const SizedBox(height: AppSpacing.sm),
                const Text(
                  'Cek sebelum meminjam',
                  style: AppTextStyles.screenTitle,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Keputusan legal atau ilegal ada di OJK. Pilih salah satu jalur '
                  'resmi di bawah.',
                  style: AppTextStyles.body,
                ),
                const SizedBox(height: AppSpacing.md),
                _ChannelCard(
                  icon: Icons.chat_bubble_outline_rounded,
                  background: AppColors.successSoft,
                  foreground: AppColors.success,
                  title: 'Buka WhatsApp OJK',
                  subtitle:
                      parameter?.ojkWhatsappDisplay ??
                      AppParams.ojkWhatsappDisplay,
                  onTap: () => _open(
                    context,
                    parameter?.ojkWhatsappUrl ?? AppParams.ojkWhatsappUrl,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                _ChannelCard(
                  icon: Icons.phone_outlined,
                  background: AppColors.infoSoft,
                  foreground: AppColors.info,
                  title: 'Telepon Kontak OJK 157',
                  subtitle: 'Layanan konsumen OJK',
                  onTap: () => _open(
                    context,
                    parameter?.ojkPhoneUrl ?? AppParams.ojkPhoneUrl,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                _ChannelCard(
                  icon: Icons.public_rounded,
                  background: AppColors.violetSoft,
                  foreground: AppColors.violet,
                  title: 'Buka direktori di ojk.go.id',
                  subtitle: 'Daftar penyelenggara berizin',
                  onTap: () => _open(
                    context,
                    parameter?.ojkWebsiteUrl ?? AppParams.ojkWebsiteUrl,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _StepsCard(),
                const SizedBox(height: AppSpacing.sm),
                _WarningNote(),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Panduan diperbarui '
                        '${parameter?.updatedAt ?? AppParams.panduanDiperbarui}',
                        style: AppTextStyles.small,
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.push('/panduan'),
                      child: const Text('Hak saat ditagih'),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: () => context.push('/kalkulator'),
                  child: const Text('Hitung biaya pinjaman'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ChannelCard extends StatelessWidget {
  const _ChannelCard({
    required this.icon,
    required this.background,
    required this.foreground,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$title, $subtitle',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.sm + AppSpacing.xxs),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadii.card),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: AppSizes.avatar,
                height: AppSizes.avatar,
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(AppRadii.avatar),
                ),
                child: Icon(icon, color: foreground, size: AppSizes.icon),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.amount),
                    const SizedBox(height: AppSpacing.xxs / 2),
                    Text(subtitle, style: AppTextStyles.small),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textFaint,
                size: AppSizes.iconSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const steps = [
      'Buka chat WhatsApp OJK',
      'Ketik "Menu"',
      'Pilih "Cek Legalitas"',
      'Ketik nama perusahaan atau aplikasi',
    ];
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Cara cek lewat WhatsApp',
            style: AppTextStyles.cardHeading,
          ),
          const SizedBox(height: AppSpacing.sm),
          for (var index = 0; index < steps.length; index++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: AppSizes.step,
                  height: AppSizes.step,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.primarySoft,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${index + 1}',
                    style: AppTextStyles.smallStrong.copyWith(
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xxs),
                    child: Text(steps[index], style: AppTextStyles.bodyMuted),
                  ),
                ),
              ],
            ),
            if (index < steps.length - 1) const SizedBox(height: AppSpacing.xs),
          ],
        ],
      ),
    );
  }
}

class _WarningNote extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm + AppSpacing.xxs),
      decoration: BoxDecoration(
        color: AppColors.warningBg,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.warningBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: AppColors.warningText,
            size: AppSizes.icon,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              'Nama aplikasi belum tentu sama dengan nama perusahaan '
              'berizin. Cocokkan perusahaan, aplikasi, dan domainnya. '
              'UpahKu tidak menentukan legal atau ilegal.',
              style: AppTextStyles.warning,
            ),
          ),
        ],
      ),
    );
  }
}
