import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_sizes.dart';
import '../../app/theme/app_text.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onHome,
    required this.onHistory,
    required this.onBills,
    required this.onLegality,
  });

  final int currentIndex;
  final VoidCallback onHome;
  final VoidCallback onHistory;
  final VoidCallback onBills;
  final VoidCallback onLegality;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: AppSizes.nav,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Row(
              children: [
                Expanded(
                  child: _NavItem(
                    label: 'Beranda',
                    icon: Icons.home_rounded,
                    selected: currentIndex == 0,
                    onTap: onHome,
                  ),
                ),
                Expanded(
                  child: _NavItem(
                    label: 'Riwayat',
                    icon: Icons.receipt_long_rounded,
                    selected: currentIndex == 1,
                    onTap: onHistory,
                  ),
                ),
                const SizedBox(width: AppSizes.addButton),
                Expanded(
                  child: _NavItem(
                    label: 'Tagihan',
                    icon: Icons.calendar_month_rounded,
                    selected: currentIndex == 2,
                    onTap: onBills,
                  ),
                ),
                Expanded(
                  child: _NavItem(
                    label: 'Cek Pinjol',
                    icon: Icons.verified_user_rounded,
                    selected: false,
                    onTap: onLegality,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textFaint;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: AppSizes.tapTarget,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: AppSizes.addButton,
            minHeight: AppSizes.tapTarget,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: AppSizes.icon, color: color),
              const SizedBox(height: AppSpacing.xxs / 2),
              Text(
                label,
                maxLines: 1,
                style: AppTextStyles.nav.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
