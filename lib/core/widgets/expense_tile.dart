import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_sizes.dart';
import '../../app/theme/app_text.dart';
import '../format/rupiah.dart';

class ExpenseTile extends StatelessWidget {
  const ExpenseTile({
    super.key,
    required this.category,
    required this.amount,
    this.note,
  });

  final String category;
  final int amount;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final cleanNote = note?.trim();
    final hasNote = cleanNote != null && cleanNote.isNotEmpty;
    final title = hasNote ? cleanNote : category;
    final initial = category.isEmpty
        ? '?'
        : category.substring(0, 1).toUpperCase();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Container(
            width: AppSizes.avatar,
            height: AppSizes.avatar,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(AppRadii.avatar),
            ),
            child: Text(
              initial,
              style: AppTextStyles.amount.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.amount,
                ),
                if (hasNote) ...[
                  const SizedBox(height: AppSpacing.xxs / 2),
                  Text(
                    category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.label.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(formatRupiah(amount), style: AppTextStyles.amount),
        ],
      ),
    );
  }
}
