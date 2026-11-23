import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screen),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.maxText),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: AppSizes.emptyIcon,
                  height: AppSizes.emptyIcon,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(AppRadii.hero),
                  ),
                  child: const Icon(
                    Icons.settings_outlined,
                    size: AppSizes.iconLarge,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Pengaturan gaji, tabungan, dan hapus data akan hadir di '
                  'rilis berikutnya.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
