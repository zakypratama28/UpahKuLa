import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_sizes.dart';
import '../../app/theme/app_text.dart';

enum InfoBannerTone { info, warning }

class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.message,
    this.tone = InfoBannerTone.info,
    this.icon = Icons.info_outline_rounded,
    this.title,
  });

  final String message;
  final InfoBannerTone tone;
  final IconData icon;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final isWarning = tone == InfoBannerTone.warning;
    final backgroundColor = isWarning
        ? AppColors.warningBg
        : AppColors.primarySoft;
    final borderColor = isWarning
        ? AppColors.warningBorder
        : AppColors.primaryBorder;
    final foreground = isWarning
        ? AppColors.warningText
        : AppColors.primaryDark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: foreground, size: AppSizes.icon),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Text(
                    title!,
                    style: AppTextStyles.sectionTitle.copyWith(
                      color: foreground,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                ],
                Text(
                  message,
                  style: isWarning ? AppTextStyles.warning : AppTextStyles.body,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
