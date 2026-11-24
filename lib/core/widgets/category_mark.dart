import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../core/params/expense_categories.dart';

class CategoryPalette {
  const CategoryPalette({
    required this.background,
    required this.foreground,
    required this.initials,
  });

  final Color background;
  final Color foreground;
  final String initials;

  static const makan = CategoryPalette(
    background: AppColors.orangeSoft,
    foreground: AppColors.orange,
    initials: 'Mk',
  );
  static const transport = CategoryPalette(
    background: AppColors.infoSoft,
    foreground: AppColors.info,
    initials: 'Tr',
  );
  static const kebutuhan = CategoryPalette(
    background: AppColors.primarySoft,
    foreground: AppColors.primaryDark,
    initials: 'Kb',
  );
  static const pulsa = CategoryPalette(
    background: AppColors.violetSoft,
    foreground: AppColors.violet,
    initials: 'Pd',
  );
  static const kiriman = CategoryPalette(
    background: AppColors.successSoft,
    foreground: AppColors.success,
    initials: 'Kk',
  );
  static const hiburan = CategoryPalette(
    background: AppColors.warningBg,
    foreground: AppColors.warningText,
    initials: 'Hb',
  );
  static const lainnya = CategoryPalette(
    background: AppColors.surfaceMuted,
    foreground: AppColors.textMuted,
    initials: 'Ln',
  );

  static CategoryPalette of(String category) {
    return switch (category) {
      ExpenseCategories.makan => makan,
      ExpenseCategories.transport => transport,
      ExpenseCategories.kebutuhanHarian => kebutuhan,
      ExpenseCategories.pulsaDanData => pulsa,
      ExpenseCategories.kirimKeluarga => kiriman,
      ExpenseCategories.hiburan => hiburan,
      _ => lainnya,
    };
  }
}

class CategoryMark extends StatelessWidget {
  const CategoryMark({
    super.key,
    required this.category,
    this.size = 36,
    this.useIcon = false,
  });

  final String category;
  final double size;
  final bool useIcon;

  IconData get _icon {
    return switch (category) {
      ExpenseCategories.makan => Icons.restaurant_rounded,
      ExpenseCategories.transport => Icons.directions_bus_rounded,
      ExpenseCategories.kebutuhanHarian => Icons.shopping_basket_rounded,
      ExpenseCategories.pulsaDanData => Icons.smartphone_rounded,
      ExpenseCategories.kirimKeluarga => Icons.favorite_rounded,
      ExpenseCategories.hiburan => Icons.movie_rounded,
      _ => Icons.receipt_long_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final palette = CategoryPalette.of(category);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: palette.background,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: useIcon
          ? Icon(_icon, color: palette.foreground, size: size * 0.5)
          : Text(
              palette.initials,
              style: TextStyle(
                fontSize: size * 0.33,
                fontWeight: FontWeight.w700,
                color: palette.foreground,
              ),
            ),
    );
  }
}
