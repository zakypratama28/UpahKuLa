import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/params/app_params.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/info_banner.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../core/widgets/step_row.dart';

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

  void _close(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.sm,
            AppSpacing.screen,
            AppSpacing.xxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => _close(context),
                    tooltip: 'Kembali',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: AppSizes.tapTarget,
                      minHeight: AppSizes.tapTarget,
                    ),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded),
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                  Text('Cek Pinjol', style: AppTextStyles.label),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text('Cek legalitas pinjaman', style: AppTextStyles.screenTitle),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Satu menit, lewat kanal resmi OJK.',
                style: AppTextStyles.body,
              ),
              const SizedBox(height: AppSpacing.lg),
              const InfoBanner(
                tone: InfoBannerTone.warning,
                icon: Icons.warning_amber_rounded,
                message:
                    'Nama aplikasi belum tentu sama dengan nama perusahaan '
                    'berizin. Cocokkan perusahaan, aplikasi, dan domain.',
              ),
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(
                label: 'Buka WhatsApp OJK',
                icon: Icons.chat_bubble_outline_rounded,
                onPressed: () => _open(context, AppParams.ojkWhatsappUrl),
              ),
              const SizedBox(height: AppSpacing.sm),
              SecondaryButton(
                label: 'Telepon Kontak OJK 157',
                icon: Icons.phone_outlined,
                onPressed: () => _open(context, AppParams.ojkPhoneUrl),
              ),
              const SizedBox(height: AppSpacing.sm),
              SecondaryButton(
                label: 'Buka ojk.go.id',
                icon: Icons.public_rounded,
                onPressed: () => _open(context, AppParams.ojkWebsiteUrl),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('Cara cek lewat WhatsApp', style: AppTextStyles.label),
                    SizedBox(height: AppSpacing.xxs),
                    StepRow(number: 1, text: 'Buka chat WhatsApp OJK'),
                    StepRow(number: 2, text: 'Ketik "Menu"'),
                    StepRow(number: 3, text: 'Pilih "Cek Legalitas"'),
                    StepRow(
                      number: 4,
                      text: 'Ketik nama perusahaan atau aplikasi',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'UpahKu tidak menentukan legal atau ilegal; keputusan ada '
                'pada OJK. Panduan diperbarui ${AppParams.panduanDiperbarui}.',
                style: AppTextStyles.small,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
