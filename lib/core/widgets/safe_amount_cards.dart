import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_sizes.dart';
import '../../app/theme/app_text.dart';
import '../format/rupiah.dart';

class HeroSafeAmount extends StatelessWidget {
  const HeroSafeAmount({
    super.key,
    required this.label,
    required this.amount,
    required this.footnote,
    required this.progress,
  });

  final String label;
  final int amount;
  final String footnote;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final clampedProgress = progress.clamp(0.0, 1.0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppRadii.hero),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.heroLabel),
          const SizedBox(height: AppSpacing.xs),
          SizedBox(
            width: double.infinity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                formatRupiah(amount),
                style: AppTextStyles.heroAmount,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(footnote, style: AppTextStyles.heroFootnote),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            child: SizedBox(
              height: AppSizes.progress,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const ColoredBox(color: AppColors.heroTrack),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: clampedProgress,
                      heightFactor: 1,
                      child: const ColoredBox(color: AppColors.onPrimary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SoftSafeAmountCard extends StatelessWidget {
  const SoftSafeAmountCard({
    super.key,
    required this.label,
    required this.amount,
    this.footnote,
    this.amountStyle = AppTextStyles.previewAmount,
  });

  final String label;
  final int amount;
  final String? footnote;
  final TextStyle amountStyle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.primaryBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: AppTextStyles.labelOnSoft),
                if (footnote != null) ...[
                  const SizedBox(height: AppSpacing.xxs / 2),
                  Text(footnote!, style: AppTextStyles.small),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(formatRupiah(amount), style: amountStyle),
            ),
          ),
        ],
      ),
    );
  }
}
