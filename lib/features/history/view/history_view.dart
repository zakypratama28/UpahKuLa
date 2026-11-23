import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/date/calendar.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/params/expense_categories.dart';
import '../../../data/providers.dart';
import '../../../domain/models/expense.dart';
import '../../home/viewmodel/home_viewmodel.dart';

class HistoryView extends ConsumerStatefulWidget {
  const HistoryView({super.key});

  @override
  ConsumerState<HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends ConsumerState<HistoryView> {
  final _searchController = TextEditingController();
  String _filter = 'Semua';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final expenses = ref.watch(allExpensesProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: expenses.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) =>
              const Center(child: Text('Riwayat belum bisa dimuat.')),
          data: (items) {
            final filtered = _filterItems(items);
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
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: Text('Riwayat', style: AppTextStyles.screenTitle),
                    ),
                    Text(
                      '${namaBulanSingkat(DateTime.now().month)} '
                      '${DateTime.now().year}',
                      style: AppTextStyles.cardCaption,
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
                    isDense: true,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children:
                        [
                              'Semua',
                              ExpenseCategories.makan,
                              ExpenseCategories.transport,
                              ExpenseCategories.pulsaDanData,
                            ]
                            .map((label) {
                              return Padding(
                                padding: const EdgeInsets.only(
                                  right: AppSpacing.xs,
                                ),
                                child: ChoiceChip(
                                  label: Text(label),
                                  selected: _filter == label,
                                  onSelected: (_) =>
                                      setState(() => _filter = label),
                                ),
                              );
                            })
                            .toList(growable: false),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                if (groups.isEmpty)
                  const _EmptyHistory()
                else
                  for (final group in groups) ...[
                    _DateHeader(
                      date: group.date,
                      total: group.total,
                      onEdit: group.items.length == 1
                          ? () => _edit(group.items.single)
                          : null,
                      onDelete: group.items.length == 1
                          ? () => _confirmDelete(group.items.single)
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    for (final expense in group.items)
                      _HistoryRow(
                        expense: expense,
                        onTap: () => _edit(expense),
                        onDelete: () => _confirmDelete(expense),
                      ),
                    const SizedBox(height: AppSpacing.md),
                  ],
              ],
            );
          },
        ),
      ),
    );
  }

  List<Expense> _filterItems(List<Expense> items) {
    final query = _searchController.text.trim().toLowerCase();
    return items
        .where((expense) {
          final matchesFilter =
              _filter == 'Semua' || expense.category == _filter;
          if (!matchesFilter) return false;
          if (query.isEmpty) return true;
          final text = '${expense.category} ${expense.note ?? ''}'
              .toLowerCase();
          return text.contains(query);
        })
        .toList(growable: false);
  }

  List<_DateGroup> _groupByDate(List<Expense> items) {
    final map = <int, List<Expense>>{};
    for (final expense in items) {
      map.putIfAbsent(toDateKey(expense.date), () => []).add(expense);
    }
    final groups = map.entries.map((entry) {
      final date = fromDateKey(entry.key);
      final total = entry.value.fold<int>(0, (sum, e) => sum + e.amount);
      return _DateGroup(date: date, items: entry.value, total: total);
    }).toList();
    groups.sort((a, b) => b.date.compareTo(a.date));
    return groups;
  }

  void _edit(Expense expense) {
    final id = expense.id;
    if (id == null) return;
    context.push('/history/edit/$id');
  }

  Future<void> _confirmDelete(Expense expense) async {
    final id = expense.id;
    if (id == null) return;
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (context) => _DeleteSheet(expense: expense),
    );
    if (confirmed != true) return;
    await ref.read(expenseRepositoryProvider).deleteExpense(id);
    ref.invalidate(allExpensesProvider);
    ref.invalidate(homeViewModelProvider);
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

class _DateHeader extends StatelessWidget {
  const _DateHeader({
    required this.date,
    required this.total,
    this.onEdit,
    this.onDelete,
  });

  final DateTime date;
  final int total;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(DateTime.now());
    final label = toDateKey(date) == toDateKey(today)
        ? 'HARI INI'
        : toDateKey(date) == toDateKey(addDays(today, -1))
        ? 'KEMARIN'
        : formatTanggalSingkat(date).toUpperCase();
    return Row(
      children: [
        Expanded(
          child: Text(
            '$label · ${formatRupiah(total)}',
            style: AppTextStyles.label,
          ),
        ),
        if (onEdit != null)
          TextButton(onPressed: onEdit, child: const Text('Ubah')),
        if (onDelete != null)
          TextButton(
            onPressed: onDelete,
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Hapus'),
          ),
      ],
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.expense,
    required this.onTap,
    required this.onDelete,
  });

  final Expense expense;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final title = (expense.note == null || expense.note!.trim().isEmpty)
        ? expense.category
        : expense.note!;
    final initial = expense.category.isEmpty
        ? '?'
        : expense.category[0].toUpperCase();
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.button),
      child: Padding(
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
                  Text(
                    '${expense.category} · ${formatJam(expense.createdAt)}',
                    style: AppTextStyles.small,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              '−${formatRupiah(expense.amount)}',
              style: AppTextStyles.amount,
            ),
            PopupMenuButton<String>(
              tooltip: 'Aksi catatan',
              onSelected: (value) {
                if (value == 'edit') onTap();
                if (value == 'delete') onDelete();
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'edit', child: Text('Ubah')),
                PopupMenuItem(value: 'delete', child: Text('Hapus')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DeleteSheet extends StatelessWidget {
  const _DeleteSheet({required this.expense});

  final Expense expense;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.danger.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.danger,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Hapus catatan ini?', style: AppTextStyles.screenTitle),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Catatan akan dihapus permanen dan uang aman hari ini dihitung '
            'ulang. Tindakan ini tidak bisa dibatalkan.',
            style: AppTextStyles.body,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            '${expense.note ?? expense.category} · '
            '${formatRupiah(expense.amount)}',
            style: AppTextStyles.amount,
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Batal'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.danger,
                  ),
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Hapus'),
                ),
              ),
            ],
          ),
        ],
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
            'Mulai catat pengeluaran pertamamu dari Beranda.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMuted,
          ),
        ],
      ),
    );
  }
}
