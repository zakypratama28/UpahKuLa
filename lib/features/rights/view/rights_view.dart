import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/params/app_params.dart';
import '../../../core/widgets/app_layout.dart';
import '../../../core/widgets/primary_button.dart';

class RightsView extends StatelessWidget {
  const RightsView({super.key});

  Future<void> _callOjk() async {
    await launchUrl(Uri.parse(AppParams.ojkPhoneUrl));
  }

  @override
  Widget build(BuildContext context) {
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
              title: 'Hak saat ditagih',
              onBack: () => context.pop(),
            ),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'Kamu punya hak',
              style: AppTextStyles.onboardingHeadline,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Penagihan yang wajar boleh. Ancaman dan penghinaan tidak.',
              style: AppTextStyles.body,
            ),
            const SizedBox(height: AppSpacing.lg),
            const _RightCard(
              icon: Icons.description_outlined,
              title: 'Potong gaji perlu surat kuasa',
              body:
                  'Pemotongan langsung dari gaji hanya sah bila kamu '
                  'menandatangani surat kuasa tertulis.',
            ),
            const SizedBox(height: AppSpacing.sm),
            const _RightCard(
              icon: Icons.record_voice_over_outlined,
              title: 'Ancaman dan penghinaan bisa dilaporkan',
              body:
                  'Menakut-nakuti, mempermalukan, atau menyebar data '
                  'pribadimu ke kontak lain boleh kamu laporkan.',
            ),
            const SizedBox(height: AppSpacing.sm),
            const _RightCard(
              icon: Icons.photo_camera_outlined,
              title: 'Simpan bukti',
              body:
                  'Tangkap layar pesan, catat tanggal dan nomor penagih '
                  'sebelum melapor.',
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Sumber: aturan OJK tentang perlindungan konsumen sektor '
              'jasa keuangan. Diperbarui ${AppParams.panduanDiperbarui}.',
              style: AppTextStyles.small,
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: 'Hubungi Kontak OJK 157',
              icon: Icons.call_outlined,
              onPressed: _callOjk,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Informasi umum, bukan nasihat hukum.',
              textAlign: TextAlign.center,
              style: AppTextStyles.small,
            ),
          ],
        ),
      ),
    );
  }
}

class _RightCard extends StatelessWidget {
  const _RightCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: AppSizes.iconButton,
            height: AppSizes.iconButton,
            decoration: const BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: AppColors.primaryDark,
              size: AppSizes.icon,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.cardTitle),
                const SizedBox(height: AppSpacing.xxs),
                Text(body, style: AppTextStyles.bodyMuted),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
