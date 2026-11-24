import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/date/calendar.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/widgets/app_layout.dart';
import '../../../core/widgets/category_mark.dart';
import '../../../data/providers.dart';
import '../../../domain/calculators/expense_period.dart';
import '../../../domain/calculators/expense_summary.dart';
import '../../../domain/models/expense.dart';
import '../../home/viewmodel/home_viewmodel.dart';

class SummaryView extends ConsumerStatefulWidget {
  const SummaryView({super.key});

  @override
  ConsumerState<SummaryView> createState() => _SummaryViewState();
}

class _SummaryViewState extends ConsumerState<SummaryView> {
  static const _tabs = ['Minggu ini', 'Siklus ini', 'Bulan lalu'];
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final expenses = ref.watch(allExpensesProvider);
    final now = ref.watch(nowProvider)();
    final cycle = ref.watch(currentCycleProvider);
    final dailyLimit = ref.watch(homeViewModelProvider).value?.plan.dailyLimit ?? 0;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          children: [
            AppPageHeader(
              title: 'Ringkasan pengeluaran',
              onBack: () => context.pop(),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppSegmentedTabs(
              labels: _tabs,
              selectedIndex: _tab,
              onSelected: (index) => setState(() => _tab = index),
            ),
            const SizedBox(height: AppSpacing.md),
            ...expenses.when(
              loading: () => [
                const Padding(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
              error: (error, stackTrace) => [
                Text('Ringkasan belum bisa dimuat.', style: AppTextStyles.body),
              ],
              data: (items) {
                final range = _range(now, cycle?.start);
                final filtered = _filter(items, range);
                final total = totalExpenseAmount(filtered);
                final average = averageSpendPerDay(
                  total: total,
                  start: range.start,
                  today: _lastDay(range, now),
                );
                final chartEnd = _lastDay(range, now);
                final chart = dailySpending(filtered, chartEnd, 7);
                return [
                  _TotalCard(
                    total: total,
                    average: average,
                    label: _tab == 2
                        ? 'Total bulan ${namaBulanPanjang(range.start.month)}'
                        : _tab == 1
                        ? 'Total siklus ${range.start.day} sampai '
                              '${chartEnd.day} '
                              '${namaBulanSingkat(chartEnd.month)}'
                        : 'Total minggu ini',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _WeekChart(
                    days: chart,
                    dailyLimit: dailyLimit,
                    today: now,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const SectionLabel('Per kategori'),
                  const SizedBox(height: AppSpacing.xs),
                  _CategoryCard(totals: categoryTotals(filtered), total: total),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => context.push('/warning'),
                      child: const Text('Lihat peringatan dini'),
                    ),
                  ),
                ];
              },
            ),
          ],
        ),
      ),
    );
  }

  ExpenseDateRange _range(DateTime now, DateTime? cycleStart) {
    return switch (_tab) {
      0 => expensePeriodRange(ExpensePeriod.week, now),
      1 => ExpenseDateRange(
        start: dateOnly(cycleStart ?? expensePeriodRange(ExpensePeriod.month, now).start),
        endExclusive: addDays(dateOnly(now), 1),
      ),
      _ => ExpenseDateRange(
        start: DateTime(now.year, now.month - 1),
        endExclusive: DateTime(now.year, now.month),
      ),
    };
  }

  DateTime _lastDay(ExpenseDateRange range, DateTime now) {
    final end = addDays(range.endExclusive, -1);
    final today = dateOnly(now);
    return end.isBefore(today) ? end : today;
  }

  List<Expense> _filter(List<Expense> items, ExpenseDateRange range) {
    return items
        .where((expense) {
          final date = dateOnly(expense.date);
          return !date.isBefore(range.start) &&
              date.isBefore(range.endExclusive);
        })
        .toList(growable: false);
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({
    required this.total,
    required this.average,
    required this.label,
  });

  final int total;
  final int average;
  final String label;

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
          Text(label, style: AppTextStyles.cardCaption),
          const SizedBox(height: AppSpacing.xxs / 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(formatRupiah(total), style: AppTextStyles.cardValue),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Rata-rata ${formatRupiah(average)}/hari',
            style: AppTextStyles.small,
          ),
        ],
      ),
    );
  }
}

class _WeekChart extends StatelessWidget {
  const _WeekChart({
    required this.days,
    required this.dailyLimit,
    required this.today,
  });

  final List<DailySpend> days;
  final int dailyLimit;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final maxValue = days.fold<int>(
      dailyLimit,
      (max, day) => day.amount > max ? day.amount : max,
    );
    final maxBar = maxValue <= 0 ? 1 : maxValue;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Belanja 7 hari terakhir', style: AppTextStyles.cardHeading),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            dailyLimit > 0
                ? 'Garis putus-putus: batas aman ${formatRupiah(dailyLimit)}'
                : 'Batas aman belum bisa dihitung',
            style: AppTextStyles.small,
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: AppSizes.chart,
            child: Stack(
              children: [
                if (dailyLimit > 0)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: AppSizes.avatar + (AppSizes.chart - AppSizes.avatar) * dailyLimit / maxBar,
                    child: CustomPaint(
                      size: const Size(double.infinity, AppSizes.hairline),
                      painter: _DashedLinePainter(),
                    ),
                  ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final day in days)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xxs / 2,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                height:
                                    (AppSizes.chart - AppSizes.avatar) *
                                    day.amount /
                                    maxBar,
                                constraints: const BoxConstraints(
                                  minHeight: AppSpacing.xxs,
                                ),
                                decoration: BoxDecoration(
                                  color: day.amount > dailyLimit &&
                                          dailyLimit > 0
                                      ? AppColors.chartOver
                                      : AppColors.primaryTile,
                                  borderRadius: BorderRadius.circular(
                                    AppRadii.field,
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xxs),
                              Text(
                                '${day.date.day}',
                                style: AppTextStyles.small.copyWith(
                                  color: toDateKey(day.date) ==
                                          toDateKey(today)
                                      ? AppColors.text
                                      : AppColors.textFaint,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = AppSizes.hairline;
    const dash = AppSpacing.xs;
    for (var x = 0.0; x < size.width; x += dash * 2) {
      canvas.drawLine(Offset(x, 0), Offset(x + dash, 0), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.totals, required this.total});

  final List<CategoryTotal> totals;
  final int total;

  @override
  Widget build(BuildContext context) {
    if (totals.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.card),
          border: Border.all(color: AppColors.border),
        ),
        child: Text('Belum ada pengeluaran.', style: AppTextStyles.bodyMuted),
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          for (var index = 0; index < totals.length; index++)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                border: index > 0
                    ? const Border(top: BorderSide(color: AppColors.borderSoft))
                    : null,
              ),
              child: Row(
                children: [
                  CategoryMark(category: totals[index].category),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      totals[index].category,
                      style: AppTextStyles.bodyStrong,
                    ),
                  ),
                  Text(
                    formatRupiah(totals[index].amount),
                    style: AppTextStyles.amount,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    total <= 0
                        ? '0%'
                        : '${(totals[index].amount * 100 / total).round()}%',
                    style: AppTextStyles.small,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
