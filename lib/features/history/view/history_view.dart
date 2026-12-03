import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/date/calendar.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/widgets/app_layout.dart';
import '../../../core/widgets/category_mark.dart';
import '../../../domain/calculators/expense_period.dart';
import '../../../domain/models/expense.dart';
import '../../expense/viewmodel/expense_viewmodel.dart';
import 'expense_delete.dart';

class HistoryView extends StatefulWidget {
  const HistoryView({super.key});

  @override
  State<HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<HistoryView> {
  static const _periods = [
    ExpensePeriod.week,
    ExpensePeriod.today,
    ExpensePeriod.month,
  ];
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ExpenseViewModel>(
      builder: (context, viewModel, _) {
        if (viewModel.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (viewModel.error != null) {
          return const Scaffold(body: _HistoryError());
        }
        final now = viewModel.today;
        final groups = viewModel.groups;
        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.xxl,
              ),
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text('Riwayat', style: AppTextStyles.screenTitle),
                    ),
                    IconButton(
                      tooltip: 'Ringkasan pengeluaran',
                      onPressed: () => context.push('/ringkasan'),
                      icon: const Icon(
                        Icons.insights_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _searchController,
                  onChanged: viewModel.setQuery,
                  decoration: const InputDecoration(
                    hintText: 'Cari catatan',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                AppSegmentedTabs(
                  labels: const ['Minggu ini', 'Hari ini', 'Bulan ini'],
                  selectedIndex: _periods.indexOf(viewModel.period),
                  onSelected: (index) => viewModel.setPeriod(_periods[index]),
                ),
                const SizedBox(height: AppSpacing.sm),
                _SummaryCard(
                  total: viewModel.total,
                  count: viewModel.items.length,
                  period: viewModel.period,
                ),
                const SizedBox(height: AppSpacing.md),
                if (groups.isEmpty)
                  const _EmptyHistory()
                else ...[
                  for (final group in groups) ...[
                    _DayHeader(date: group.date, today: now),
                    const SizedBox(height: AppSpacing.xs),
                    _DayCard(
                      group: group,
                      onDelete: (expense) => _confirmDelete(expense, viewModel),
                      onOpen: _openDetail,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  Text(
                    'Geser catatan ke kiri untuk mengubah atau menghapus.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.small,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  void _openDetail(Expense expense) {
    final id = expense.id;
    if (id == null) return;
    context.push('/riwayat/detail/$id');
  }

  Future<void> _confirmDelete(
    Expense expense,
    ExpenseViewModel viewModel,
  ) async {
    final confirmed = await confirmDeleteExpense(context, expense);
    if (!confirmed || !mounted) return;
    await deleteExpenseWithUndo(context, viewModel, expense);
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.total,
    required this.count,
    required this.period,
  });

  final int total;
  final int count;
  final ExpensePeriod period;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  period == ExpensePeriod.today
                      ? 'Total hari ini'
                      : 'Total pengeluaran',
                  style: AppTextStyles.cardCaption,
                ),
                const SizedBox(height: AppSpacing.xxs / 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    formatRupiah(total),
                    style: AppTextStyles.cardValue,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(AppRadii.button),
            ),
            child: Text(
              '$count catatan',
              style: AppTextStyles.smallStrong.copyWith(
                color: AppColors.primaryDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.date, required this.today});

  final DateTime date;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final day = dateOnly(today);
    final label = toDateKey(date) == toDateKey(day)
        ? 'HARI INI'
        : toDateKey(date) == toDateKey(addDays(day, -1))
        ? 'KEMARIN'
        : null;
    final text = label == null
        ? formatHariTanggalSingkat(date).toUpperCase()
        : '$label · ${formatHariTanggalSingkat(date).toUpperCase()}';
    return Text(text, style: AppTextStyles.sectionLabel);
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.group,
    required this.onDelete,
    required this.onOpen,
  });

  final ExpenseDayGroup group;
  final ValueChanged<Expense> onDelete;
  final ValueChanged<Expense> onOpen;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.card),
          border: Border.all(color: AppColors.border),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.card),
          child: Column(
            children: [
              for (var index = 0; index < group.items.length; index++)
                _SwipeDeleteRow(
                  expense: group.items[index],
                  onDelete: () => onDelete(group.items[index]),
                  showDivider: index > 0,
                  child: _HistoryRow(
                    expense: group.items[index],
                    onTap: () => onOpen(group.items[index]),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.expense, required this.onTap});

  final Expense expense;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final title = (expense.note == null || expense.note!.trim().isEmpty)
        ? expense.category
        : expense.note!;
    return InkWell(
      onTap: onTap,
      child: Container(
        color: AppColors.surface,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm + AppSpacing.xxs,
          vertical: AppSpacing.xs + AppSpacing.xxs,
        ),
        child: Row(
          children: [
            CategoryMark(category: expense.category),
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
                    '${expense.category} · ${formatJam(expense.createdAt)}',
                    style: AppTextStyles.small,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(formatRupiah(expense.amount), style: AppTextStyles.amount),
          ],
        ),
      ),
    );
  }
}

class _SwipeDeleteRow extends StatelessWidget {
  const _SwipeDeleteRow({
    required this.expense,
    required this.child,
    required this.onDelete,
    required this.showDivider,
  });

  final Expense expense;
  final Widget child;
  final VoidCallback onDelete;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(top: BorderSide(color: AppColors.borderSoft))
            : null,
      ),
      child: Dismissible(
        key: ValueKey('catatan-${expense.id}'),
        direction: DismissDirection.endToStart,
        background: Container(
          color: AppColors.dangerStrong,
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.onPrimary,
                size: AppSizes.icon,
              ),
              const SizedBox(width: AppSpacing.xxs),
              Text(
                'Hapus',
                style: AppTextStyles.smallStrong.copyWith(
                  color: AppColors.onPrimary,
                ),
              ),
            ],
          ),
        ),
        confirmDismiss: (_) {
          onDelete();
          return Future<bool>.value(false);
        },
        child: child,
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.receipt_long_rounded,
            size: AppSizes.emptyIcon,
            color: AppColors.textFaint,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('Belum ada catatan.', style: AppTextStyles.sectionTitle),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Mulai catat pengeluaran pertamamu dari tombol + di bawah.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMuted,
          ),
        ],
      ),
    );
  }
}

class _HistoryError extends StatelessWidget {
  const _HistoryError();

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Riwayat belum bisa dimuat.'));
  }
}
