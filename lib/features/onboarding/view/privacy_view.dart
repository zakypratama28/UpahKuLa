import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/widgets/app_layout.dart';

/// Dibuka lewat MaterialPageRoute dari Onboarding 3 (demo navigasi).
class PrivacyView extends StatelessWidget {
  const PrivacyView({super.key});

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
              title: 'Kebijakan data',
              onBack: () => Navigator.of(context).pop(),
            ),
            const SizedBox(height: AppSpacing.md),
            const Text('Data tetap di HP-mu', style: AppTextStyles.cardTitle),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'UpahKu tidak mengirim catatan, tagihan, atau profil gajimu ke '
              'server mana pun. Akun, data keuangan, dan pengaturan hanya '
              'tersimpan di perangkat ini.',
              style: AppTextStyles.body,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Menghapus aplikasi atau memilih "Hapus semua data" akan '
              'menghilangkan data secara permanen. Karena tidak ada cadangan '
              'cloud, data tidak bisa dipulihkan.',
              style: AppTextStyles.body,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Notifikasi dijadwalkan di perangkat dan tetap berfungsi tanpa '
              'internet.',
              style: AppTextStyles.body,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Terakhir diperbarui 15 Nov 2026',
              style: AppTextStyles.small.copyWith(color: AppColors.textFaint),
            ),
          ],
        ),
      ),
    );
  }
}
