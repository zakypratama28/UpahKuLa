import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_sizes.dart';
import '../core/widgets/app_bottom_nav.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _goBranch(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/home/add'),
        tooltip: 'Catat pengeluaran',
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        elevation: AppSizes.addElevation,
        shape: const CircleBorder(),
        child: const Icon(Icons.add_rounded, size: AppSizes.iconLarge),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: AppBottomNav(
        currentIndex: navigationShell.currentIndex,
        onHome: () => _goBranch(0),
        onHistory: () => _goBranch(1),
        onLegality: () => context.push('/legality'),
        onProfile: () => _goBranch(2),
      ),
    );
  }
}
