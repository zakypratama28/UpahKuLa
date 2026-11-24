import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_sizes.dart';
import '../../app/theme/app_text.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onSelect,
    required this.onAdd,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd;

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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _NavItem(
                    label: 'Beranda',
                    icon: Icons.home_rounded,
                    selected: currentIndex == 0,
                    onTap: () => onSelect(0),
                  ),
                ),
                Expanded(
                  child: _NavItem(
                    label: 'Riwayat',
                    icon: Icons.list_alt_rounded,
                    selected: currentIndex == 1,
                    onTap: () => onSelect(1),
                  ),
                ),
                SizedBox(
                  width: AppSizes.addButton + AppSpacing.sm,
                  child: Center(
                    child: Transform.translate(
                      offset: const Offset(0, -AppSpacing.md),
                      child: Semantics(
                        button: true,
                        label: 'Catat pengeluaran',
                        child: Material(
                          color: AppColors.primary,
                          shape: const CircleBorder(),
                          elevation: AppSizes.addElevation,
                          child: InkWell(
                            onTap: onAdd,
                            customBorder: const CircleBorder(),
                            child: const SizedBox(
                              width: AppSizes.addButton,
                              height: AppSizes.addButton,
                              child: Icon(
                                Icons.add_rounded,
                                size: AppSizes.iconLarge,
                                color: AppColors.onPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: _NavItem(
                    label: 'Tagihan',
                    icon: Icons.calendar_month_rounded,
                    selected: currentIndex == 2,
                    onTap: () => onSelect(2),
                  ),
                ),
                Expanded(
                  child: _NavItem(
                    label: 'Akun',
                    icon: Icons.person_rounded,
                    selected: currentIndex == 3,
                    onTap: () => onSelect(3),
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
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.nav.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
