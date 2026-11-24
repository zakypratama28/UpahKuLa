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
import '../../../domain/models/expense.dart';
import 'expense_delete.dart';

class HistoryView extends ConsumerStatefulWidget {
  const HistoryView({super.key});

  @override
  ConsumerState<HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends ConsumerState<HistoryView> {
  static const _periods = [
    ExpensePeriod.week,
    ExpensePeriod.today,
    ExpensePeriod.month,
  ];
  ExpensePeriod _period = ExpensePeriod.week;
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final expenses = ref.watch(allExpensesProvider);
    final now = ref.watch(nowProvider)();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: expenses.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => const _HistoryError(),
          data: (items) {
            final query = _searchController.text.trim().toLowerCase();
            final searched = query.isEmpty
                ? items
                : items
                      .where(
                        (expense) =>
                            (expense.note ?? '').toLowerCase().contains(query) ||
                            expense.category.toLowerCase().contains(query),
                      )
                      .toList(growable: false);
            final filtered = filterExpensesForPeriod(searched, _period, now);
            final total = totalExpenseAmount(filtered);
            final groups = _groupByDate(filtered);
            return ListView(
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
                      onPressed: () => context.push('/summary'),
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
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    hintText: 'Cari catatan',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                AppSegmentedTabs(
                  labels: const ['Minggu ini', 'Hari ini', 'Bulan ini'],
                  selectedIndex: _periods.indexOf(_period),
                  onSelected: (index) {
                    setState(() => _period = _periods[index]);
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                _SummaryCard(
                  total: total,
                  count: filtered.length,
                  period: _period,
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
                      onEdit: _edit,
                      onDelete: _confirmDelete,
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
            );
          },
        ),
      ),
    );
  }

  List<_DateGroup> _groupByDate(List<Expense> items) {
    final map = <int, List<Expense>>{};
    for (final expense in items) {
      map.putIfAbsent(toDateKey(expense.date), () => []).add(expense);
    }
    final groups = map.entries.map((entry) {
      final date = fromDateKey(entry.key);
      final sorted = List<Expense>.of(entry.value)
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return _DateGroup(
        date: date,
        items: sorted,
        total: totalExpenseAmount(sorted),
      );
    }).toList();
    groups.sort((a, b) => b.date.compareTo(a.date));
    return groups;
  }

  void _edit(Expense expense) {
    final id = expense.id;
    if (id == null) return;
    context.push('/history/edit/$id');
  }

  void _openDetail(Expense expense) {
    final id = expense.id;
    if (id == null) return;
    context.push('/history/detail/$id');
  }

  Future<void> _confirmDelete(Expense expense) async {
    final confirmed = await confirmDeleteExpense(context, expense);
    if (!confirmed || !mounted) return;
    await deleteExpenseWithUndo(context, ref, expense);
  }
}

class _DateGroup {
  const _DateGroup({
    required this.date,
    required this.items,
    required this.total,
  });

  final DateTime date;
  final List<Expense> items;
  final int total;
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
    required this.onEdit,
    required this.onDelete,
    required this.onOpen,
  });

  final _DateGroup group;
  final ValueChanged<Expense> onEdit;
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
                _SwipeActionRow(
                  onEdit: () => onEdit(group.items[index]),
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

class _SwipeActionRow extends StatefulWidget {
  const _SwipeActionRow({
    required this.child,
    required this.onEdit,
    required this.onDelete,
    required this.showDivider,
  });

  final Widget child;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final bool showDivider;

  @override
  State<_SwipeActionRow> createState() => _SwipeActionRowState();
}

class _SwipeActionRowState extends State<_SwipeActionRow> {
  static const _actionWidth = AppSizes.swipeAction;
  double _offset = 0;

  void _onDragUpdate(DragUpdateDetails details) {
    setState(() {
      _offset = (_offset + details.delta.dx).clamp(-_actionWidth, 0.0);
    });
  }

  void _onDragEnd(DragEndDetails details) {
    final opening =
        details.primaryVelocity != null && details.primaryVelocity! < -250;
    final closing =
        details.primaryVelocity != null && details.primaryVelocity! > 250;
    setState(() {
      if (closing) {
        _offset = 0;
      } else if (opening || _offset.abs() > _actionWidth / 2) {
        _offset = -_actionWidth;
      } else {
        _offset = 0;
      }
    });
  }

  void _run(VoidCallback action) {
    setState(() => _offset = 0);
    action();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragUpdate: _onDragUpdate,
      onHorizontalDragEnd: _onDragEnd,
      child: Container(
        decoration: BoxDecoration(
          border: widget.showDivider
              ? const Border(top: BorderSide(color: AppColors.borderSoft))
              : null,
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Align(
                alignment: Alignment.centerRight,
                child: SizedBox(
                  width: _actionWidth,
                  child: Row(
                    children: [
                      _SwipeAction(
                        label: 'Ubah',
                        icon: Icons.edit_outlined,
                        color: AppColors.info,
                        onTap: () => _run(widget.onEdit),
                      ),
                      _SwipeAction(
                        label: 'Hapus',
                        icon: Icons.delete_outline_rounded,
                        color: AppColors.dangerStrong,
                        onTap: () => _run(widget.onDelete),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              curve: Curves.easeOutCubic,
              transform: Matrix4.translationValues(_offset, 0, 0),
              child: widget.child,
            ),
          ],
        ),
      ),
    );
  }
}

class _SwipeAction extends StatelessWidget {
  const _SwipeAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        label: label,
        child: Material(
          color: color,
          child: InkWell(
            onTap: onTap,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: AppColors.onPrimary, size: AppSizes.icon),
                const SizedBox(height: AppSpacing.xxs / 2),
                Text(
                  label,
                  style: AppTextStyles.smallStrong.copyWith(
                    color: AppColors.onPrimary,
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
