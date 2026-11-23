import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/date/calendar.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../data/providers.dart';
import '../../auth/viewmodel/auth_viewmodel.dart';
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
    final user = ref.watch(authControllerProvider).user;
    final name = user?.name.split(' ').first ?? 'Kamu';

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
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.xxl,
            ),
            children: [
              _Header(name: name, state: state),
              const SizedBox(height: AppSpacing.md),
              _HeroCard(state: state),
              const SizedBox(height: AppSpacing.md),
              _QuickActions(
                onAdd: () => context.push('/home/add'),
                onBills: () => context.push('/bills'),
                onLegality: () => context.push('/legality'),
                onCalculator: () => context.push('/calculator'),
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
              const SizedBox(height: AppSpacing.xxs),
              if (state.todayExpenses.isEmpty)
                _EmptyToday()
              else
                for (final expense in state.todayExpenses)
                  _TodayRow(
                    category: expense.category,
                    note: expense.note,
                    amount: expense.amount,
                    time: expense.createdAt,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.name, required this.state});

  final String name;
  final HomeState state;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Halo, $name', style: AppTextStyles.label),
              const SizedBox(height: 2),
              Text(
                'Gajian ${formatTanggalBulan(state.cycle.nextPayday)} · '
                '${state.cycle.daysRemaining} hari lagi',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.cycleTitle,
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        _IconBox(
          icon: Icons.notifications_none_rounded,
          tooltip: 'Notifikasi',
          showDot: true,
          onTap: () => context.push('/notifications'),
        ),
      ],
    );
  }
}

class _IconBox extends StatelessWidget {
  const _IconBox({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.showDot = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.button),
        child: Container(
          width: AppSizes.tapTarget,
          height: AppSizes.tapTarget,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadii.button),
            border: Border.all(color: AppColors.border),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: AppSizes.icon, color: AppColors.text),
              if (showDot)
                Positioned(
                  top: 10,
                  right: 11,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppColors.danger,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.surface, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final progress = state.plan.dailyLimit <= 0
        ? (state.plan.spentToday > 0 ? 1.0 : 0.0)
        : state.plan.spentToday / state.plan.dailyLimit;
    final warning = _forecastWarning(state);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppRadii.hero),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('UANG AMAN HARI INI', style: AppTextStyles.heroLabel),
          const SizedBox(height: AppSpacing.xxs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatRupiah(state.plan.remainingToday),
              style: AppTextStyles.heroAmount,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Terpakai ${formatRupiah(state.plan.spentToday)}',
            style: AppTextStyles.heroFootnote,
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Batas harian ${formatRupiah(state.plan.dailyLimit)}',
            style: AppTextStyles.heroFootnote,
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            child: SizedBox(
              height: AppSizes.progress,
              child: Stack(
                children: [
                  const ColoredBox(color: AppColors.heroTrack),
                  FractionallySizedBox(
                    widthFactor: progress.clamp(0.0, 1.0),
                    heightFactor: 1,
                    child: const ColoredBox(color: AppColors.onPrimary),
                  ),
                ],
              ),
            ),
          ),
          if (warning != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.onPrimary.withAlpha(28),
                borderRadius: BorderRadius.circular(AppRadii.button),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.trending_down_rounded,
                    color: AppColors.onPrimary,
                    size: AppSizes.icon,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(warning, style: AppTextStyles.heroWarning),
                        const SizedBox(height: 2),
                        InkWell(
                          onTap: () => context.push('/warning'),
                          child: Text(
                            'Lihat 3 langkah',
                            style: AppTextStyles.heroWarningLink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String? _forecastWarning(HomeState state) {
    if (state.plan.spentBeforeToday <= 0) return null;
    final today = dateOnly(DateTime.now());
    final elapsed = math.max(1, today.difference(state.cycle.start).inDays + 1);
    final average = (state.plan.spentBeforeToday / elapsed).ceil();
    if (average <= 0) return null;
    final days = state.plan.remainingBudget ~/ average;
    final runout = addDays(today, days);
    if (!runout.isBefore(state.cycle.nextPayday)) return null;
    final daysBefore = state.cycle.nextPayday.difference(runout).inDays;
    return 'Uang diperkirakan habis ${formatTanggalSingkat(runout)} · '
        '$daysBefore hari sebelum gajian.';
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.onAdd,
    required this.onBills,
    required this.onLegality,
    required this.onCalculator,
  });

  final VoidCallback onAdd;
  final VoidCallback onBills;
  final VoidCallback onLegality;
  final VoidCallback onCalculator;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickAction(
            icon: Icons.edit_note_rounded,
            label: 'Catat',
            onTap: onAdd,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: _QuickAction(
            icon: Icons.calendar_month_rounded,
            label: 'Tagihan',
            onTap: onBills,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: _QuickAction(
            icon: Icons.verified_user_rounded,
            label: 'Cek pinjol',
            onTap: onLegality,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: _QuickAction(
            icon: Icons.calculate_rounded,
            label: 'Kalkulator',
            onTap: onCalculator,
          ),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.button),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadii.card),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Icon(icon, color: AppColors.primary, size: AppSizes.iconLarge),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.nav,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TodayRow extends StatelessWidget {
  const _TodayRow({
    required this.category,
    required this.note,
    required this.amount,
    required this.time,
  });

  final String category;
  final String? note;
  final int amount;
  final DateTime time;

  @override
  Widget build(BuildContext context) {
    final title = (note == null || note!.trim().isEmpty) ? category : note!;
    final initial = category.isEmpty ? '?' : category[0].toUpperCase();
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
              style: AppTextStyles.label.copyWith(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.amount,
                ),
                const SizedBox(height: 2),
                Text(
                  '$category · ${formatJam(time)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.small,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text('−${formatRupiah(amount)}', style: AppTextStyles.amount),
        ],
      ),
    );
  }
}

class _EmptyToday extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.receipt_long_rounded, color: AppColors.textFaint),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Belum ada pengeluaran hari ini.',
              style: AppTextStyles.bodyMuted,
            ),
          ),
        ],
      ),
    );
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
