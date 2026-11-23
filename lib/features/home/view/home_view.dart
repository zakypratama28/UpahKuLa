import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/expense_tile.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/safe_amount_cards.dart';
import '../../../data/providers.dart';
import '../viewmodel/home_viewmodel.dart';

class HomeView extends ConsumerStatefulWidget {
  const HomeView({super.key});

  @override
  ConsumerState<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends ConsumerState<HomeView>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(currentCycleProvider);
      ref.invalidate(homeViewModelProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final home = ref.watch(homeViewModelProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: home.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => _HomeError(
            onRetry: () {
              ref.invalidate(currentCycleProvider);
              ref.invalidate(homeViewModelProvider);
            },
          ),
          data: (state) => ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.lg,
              AppSpacing.screen,
              AppSpacing.xxl,
            ),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Siklus gaji', style: AppTextStyles.label),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          formatRentangSiklus(
                            state.cycle.start,
                            state.cycle.endInclusive,
                          ),
                          style: AppTextStyles.cycleTitle,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => context.push('/settings'),
                    tooltip: 'Pengaturan',
                    constraints: const BoxConstraints(
                      minWidth: AppSizes.tapTarget,
                      minHeight: AppSizes.tapTarget,
                    ),
                    icon: const Icon(Icons.settings_outlined),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              HeroSafeAmount(
                label: 'Uang aman hari ini',
                amount: state.plan.remainingToday,
                footnote:
                    'Dari batas ${formatRupiah(state.plan.dailyLimit)}, '
                    'terpakai ${formatRupiah(state.plan.spentToday)}',
                progress: _progress(state),
              ),
              const SizedBox(height: AppSpacing.sm),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('Gajian', style: AppTextStyles.label),
                            const SizedBox(height: AppSpacing.xxs),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '${state.cycle.daysRemaining} hari lagi',
                                style: AppTextStyles.cardValue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('Tabungan', style: AppTextStyles.label),
                            const SizedBox(height: AppSpacing.xxs),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                formatRupiah(state.plan.budget.savings),
                                style: AppTextStyles.cardValue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                onTap: () => context.push('/legality'),
                child: Row(
                  children: [
                    const Icon(
                      Icons.verified_user_rounded,
                      color: AppColors.primary,
                      size: AppSizes.iconLarge,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Mau meminjam? Cek dulu.',
                            style: AppTextStyles.cardHeading,
                          ),
                          const SizedBox(height: AppSpacing.xxs / 2),
                          Text(
                            'Satu menit lewat kanal resmi OJK',
                            style: AppTextStyles.cardCaption,
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textFaint,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              Row(
                children: [
                  Expanded(
                    child: Text('Hari ini', style: AppTextStyles.sectionTitle),
                  ),
                  TextButton(
                    onPressed: () => context.go('/history'),
                    child: const Text('Lihat semua'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              if (state.todayExpenses.isEmpty)
                AppCard(
                  child: Row(
                    children: [
                      const Icon(
                        Icons.receipt_long_rounded,
                        color: AppColors.textFaint,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          'Belum ada pengeluaran hari ini.',
                          style: AppTextStyles.bodyMuted,
                        ),
                      ),
                    ],
                  ),
                )
              else
                for (final expense in state.todayExpenses)
                  ExpenseTile(
                    category: expense.category,
                    amount: expense.amount,
                    note: expense.note,
                  ),
            ],
          ),
        ),
      ),
    );
  }

  double _progress(HomeState state) {
    if (state.plan.dailyLimit <= 0) {
      return state.plan.spentToday > 0 ? 1 : 0;
    }
    return state.plan.spentToday / state.plan.dailyLimit;
  }
}

class _HomeError extends StatelessWidget {
  const _HomeError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.screen),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxText),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: AppSizes.emptyIcon,
                color: AppColors.textFaint,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Data beranda belum bisa dimuat.',
                textAlign: TextAlign.center,
                style: AppTextStyles.sectionTitle,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Periksa kembali pengaturan gajimu, lalu coba lagi.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMuted,
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(label: 'Coba lagi', onPressed: onRetry),
            ],
          ),
        ),
      ),
    );
  }
}
