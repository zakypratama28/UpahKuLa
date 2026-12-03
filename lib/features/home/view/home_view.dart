import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/widgets/category_mark.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../domain/calculators/runout_forecast.dart';
import '../../../domain/models/expense.dart';
import '../../auth/viewmodel/auth_viewmodel.dart';
import '../../notifications/viewmodel/notification_viewmodel.dart';
import '../../settings/viewmodel/settings_viewmodel.dart';
import '../viewmodel/home_viewmodel.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> with WidgetsBindingObserver {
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
      context.read<HomeViewModel>().refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer4<
      HomeViewModel,
      AuthViewModel,
      NotificationViewModel,
      SettingsViewModel
    >(
      builder: (context, home, auth, notifications, settings, _) {
        final name = auth.user?.name.split(' ').first ?? 'Kamu';
        final now = home.currentDate;
        final state = home.state;
        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: home.isLoading
                ? const Center(child: CircularProgressIndicator())
                : state == null
                ? _HomeError(onRetry: home.refresh)
                : ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.lg,
                      AppSpacing.lg,
                      AppSpacing.xxl,
                    ),
                    children: [
                      _Header(
                        name: name,
                        date: now,
                        unreadCount: settings.notificationsEnabled
                            ? notifications.unreadCount
                            : 0,
                        onNotifications: () => context.push('/notifikasi'),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _HeroCard(state: state),
                      if (state.forecast.atRisk &&
                          settings.warningEnabled &&
                          state.forecast.estimatedRunout != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        _WarningCard(
                          forecast: state.forecast,
                          onTap: () => context.push('/peringatan'),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.sm),
                      _QuickActions(
                        onAdd: () => context.push('/catat'),
                        onLegality: () => context.push('/legalitas'),
                        onCalculator: () => context.push('/kalkulator'),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Catatan hari ini',
                              style: AppTextStyles.sectionTitle,
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.go('/riwayat'),
                            child: const Text('Lihat semua'),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      if (state.todayExpenses.isEmpty)
                        _EmptyToday(onAdd: () => context.push('/catat'))
                      else
                        _TodayCard(expenses: state.todayExpenses),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.name,
    required this.date,
    required this.unreadCount,
    required this.onNotifications,
  });

  final String name;
  final DateTime date;
  final int unreadCount;
  final VoidCallback onNotifications;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(formatTanggalPanjang(date), style: AppTextStyles.small),
              const SizedBox(height: AppSpacing.xxs / 2),
              Text(
                'Halo, $name',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.screenTitle,
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Semantics(
          button: true,
          label: unreadCount > 0
              ? 'Notifikasi, $unreadCount belum dibaca'
              : 'Notifikasi',
          child: InkWell(
            onTap: onNotifications,
            customBorder: const CircleBorder(),
            child: Container(
              width: AppSizes.iconButton,
              height: AppSizes.iconButton,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(
                    Icons.notifications_none_rounded,
                    size: AppSizes.iconLarge,
                    color: AppColors.textBody,
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      top: 10,
                      right: 11,
                      child: Container(
                        width: AppSizes.unreadDot,
                        height: AppSizes.unreadDot,
                        decoration: BoxDecoration(
                          color: AppColors.dangerStrong,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.surface,
                            width: AppSpacing.xxs / 2,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final limit = state.plan.dailyLimit;
    final progress = limit <= 0
        ? (state.plan.spentToday > 0 ? 1.0 : 0.0)
        : (state.plan.spentToday / limit).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppRadii.hero),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Uang Aman Hari Ini', style: AppTextStyles.heroLabel),
          const SizedBox(height: AppSpacing.sm),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(formatRupiah(limit), style: AppTextStyles.heroAmount),
          ),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            child: SizedBox(
              height: AppSizes.progress,
              child: Stack(
                children: [
                  const ColoredBox(color: AppColors.heroTrack),
                  FractionallySizedBox(
                    widthFactor: progress,
                    heightFactor: 1,
                    child: const ColoredBox(color: AppColors.onPrimary),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Terpakai ${formatRupiah(state.plan.spentToday)}',
                  style: AppTextStyles.heroFootnote,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'Sisa ${formatRupiah(state.plan.remainingToday)}',
                style: AppTextStyles.heroFootnote,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _HeroMetric(
                  label: 'Menuju gajian',
                  value: '${state.cycle.daysRemaining} hari',
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: _HeroMetric(
                  label: 'Sisa bulan ini',
                  value: formatRupiah(state.remainingThisMonth),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryTile,
        borderRadius: BorderRadius.circular(AppRadii.button),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.heroMiniLabel),
          const SizedBox(height: AppSpacing.xxs / 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: AppTextStyles.heroMiniValue),
          ),
        ],
      ),
    );
  }
}

class _WarningCard extends StatelessWidget {
  const _WarningCard({required this.forecast, required this.onTap});

  final RunoutForecast forecast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final runout = forecast.estimatedRunout!;
    final daysBefore = forecast.daysBeforePayday;
    final beforeText = daysBefore <= 0
        ? 'pada hari gajian'
        : daysBefore == 1
        ? 'satu hari sebelum gajian'
        : '$daysBefore hari sebelum gajian';
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm + AppSpacing.xxs,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: AppColors.warningBg,
            border: Border.all(color: AppColors.warningBorder),
            borderRadius: BorderRadius.circular(AppRadii.card),
          ),
          child: Row(
            children: [
              Container(
                width: AppSizes.avatar,
                height: AppSizes.avatar,
                decoration: const BoxDecoration(
                  color: AppColors.warningSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.warningText,
                  size: AppSizes.icon,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: 'Uang diperkirakan habis ',
                    children: [
                      TextSpan(
                        text: '${formatTanggalBulan(runout)},',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      TextSpan(text: ' $beforeText.'),
                    ],
                  ),
                  style: AppTextStyles.heroWarning,
                ),
              ),
              const SizedBox(width: AppSpacing.xxs),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.warningText,
                size: AppSizes.icon,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.onAdd,
    required this.onLegality,
    required this.onCalculator,
  });

  final VoidCallback onAdd;
  final VoidCallback onLegality;
  final VoidCallback onCalculator;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickAction(
            icon: Icons.add_rounded,
            label: 'Catat',
            background: AppColors.primarySoft,
            foreground: AppColors.primary,
            onTap: onAdd,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: _QuickAction(
            icon: Icons.verified_user_outlined,
            label: 'Cek Legalitas',
            background: AppColors.infoSoft,
            foreground: AppColors.info,
            onTap: onLegality,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: _QuickAction(
            icon: Icons.calculate_outlined,
            label: 'Hitung pinjaman',
            background: AppColors.violetSoft,
            foreground: AppColors.violet,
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
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadii.card),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Container(
                width: AppSizes.avatar,
                height: AppSizes.avatar,
                decoration: BoxDecoration(
                  color: background,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: foreground, size: AppSizes.icon),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.nav.copyWith(
                  color: AppColors.text,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.expenses});

  final List<Expense> expenses;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          for (var index = 0; index < expenses.length; index++)
            _TodayRow(expense: expenses[index], showDivider: index > 0),
        ],
      ),
    );
  }
}

class _TodayRow extends StatelessWidget {
  const _TodayRow({required this.expense, required this.showDivider});

  final Expense expense;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final note = expense.note;
    final category = expense.category;
    final title = note == null || note.trim().isEmpty ? category : note;
    final date = expense.createdAt;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + AppSpacing.xxs,
        vertical: AppSpacing.xs + AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(top: BorderSide(color: AppColors.borderSoft))
            : null,
      ),
      child: Row(
        children: [
          CategoryMark(category: category),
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
                Text(
                  '$category · ${formatJam(date)}',
                  style: AppTextStyles.small,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(formatRupiah(expense.amount), style: AppTextStyles.amount),
        ],
      ),
    );
  }
}

class _EmptyToday extends StatelessWidget {
  const _EmptyToday({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Belum ada catatan hari ini', style: AppTextStyles.sectionTitle),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Catat pengeluaran pertamamu. Cukup tiga ketukan: nominal, '
            'kategori, simpan.',
            style: AppTextStyles.bodyMuted,
          ),
          const SizedBox(height: AppSpacing.xs),
          TextButton(
            onPressed: onAdd,
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            child: const Text('Catat pengeluaran'),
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
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: SizedBox(
          width: AppSizes.maxText,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: AppSizes.emptyIcon,
                color: AppColors.textFaint,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Uang aman belum bisa dihitung.',
                textAlign: TextAlign.center,
                style: AppTextStyles.sectionTitle,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Coba muat ulang. Data tetap tersimpan di HP ini.',
                textAlign: TextAlign.center,
                style: AppTextStyles.body,
              ),
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(label: 'Coba lagi', onPressed: onRetry),
            ],
          ),
        ),
      ),
    );
  }
}
