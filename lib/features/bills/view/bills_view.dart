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
import '../../../core/widgets/app_layout.dart';
import '../../../data/providers.dart';
import '../../../domain/models/bill.dart';
import '../../../domain/models/expense.dart';
import '../../notifications/viewmodel/notifications_viewmodel.dart';

class BillsView extends ConsumerStatefulWidget {
  const BillsView({super.key});

  @override
  ConsumerState<BillsView> createState() => _BillsViewState();
}

class _BillsViewState extends ConsumerState<BillsView> {
  bool _showPaid = false;

  @override
  Widget build(BuildContext context) {
    final bills = ref.watch(billsProvider);
    final now = ref.watch(nowProvider)();
    final today = dateOnly(now);

    return Scaffold(
      floatingActionButton: _AddBillButton(
        onPressed: () => context.push('/tagihan/baru'),
      ),
      body: SafeArea(
        bottom: false,
        child: bills.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) =>
              const Center(child: Text('Tagihan belum bisa dimuat.')),
          data: (items) {
            final monthBills = items
                .where(
                  (bill) =>
                      bill.dueDate.year == today.year &&
                      bill.dueDate.month == today.month,
                )
                .toList(growable: false);
            final unpaid =
                monthBills.where((bill) => !bill.paid).toList(growable: false)
                  ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
            final paid =
                monthBills.where((bill) => bill.paid).toList(growable: false)
                  ..sort((a, b) => b.dueDate.compareTo(a.dueDate));
            final lateCount = unpaid
                .where((bill) => bill.dueDate.isBefore(today))
                .length;
            final visible = _showPaid ? paid : unpaid;
            final total = visible.fold<int>(
              0,
              (sum, bill) => sum + bill.amount,
            );
            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSizes.nav + AppSpacing.xl,
              ),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    const Expanded(
                      child: Text('Tagihan', style: AppTextStyles.screenTitle),
                    ),
                    Text(formatBulanTahun(today), style: AppTextStyles.small),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                AppSegmentedTabs(
                  labels: const ['Belum lunas', 'Lunas'],
                  selectedIndex: _showPaid ? 1 : 0,
                  onSelected: (index) => setState(() => _showPaid = index == 1),
                ),
                const SizedBox(height: AppSpacing.sm),
                _SummaryCard(
                  total: total,
                  label: _showPaid ? 'Sudah lunas' : 'Belum lunas',
                  lateCount: _showPaid ? null : lateCount,
                  paidCount: _showPaid ? paid.length : null,
                ),
                const SizedBox(height: AppSpacing.md),
                if (visible.isEmpty)
                  _EmptyBills(paid: _showPaid)
                else
                  for (final bill in visible) ...[
                    _BillCard(
                      bill: bill,
                      today: today,
                      onPaid: () => _markPaid(ref, bill),
                      onDelete: () => _delete(ref, bill),
                      onRepeat: () => _repeat(ref, bill),
                      onEdit: () {
                        final id = bill.id;
                        if (id != null) context.push('/tagihan/$id');
                      },
                    ),
                    const SizedBox(height: AppSpacing.xs),
                  ],
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _markPaid(WidgetRef ref, Bill bill) async {
    final id = bill.id;
    if (id == null) return;
    final now = DateTime.now();
    await ref.read(billRepositoryProvider).markPaid(id, now);
    await ref
        .read(expenseRepositoryProvider)
        .addExpense(
          Expense(
            date: dateOnly(now),
            amount: bill.amount,
            category: ExpenseCategories.kebutuhanHarian,
            note: bill.name,
            createdAt: now,
          ),
        );
    ref.invalidate(billsProvider);
    ref.invalidate(allExpensesProvider);
    await ref.read(notificationSettingsProvider.notifier).syncSchedules();
  }

  Future<void> _delete(WidgetRef ref, Bill bill) async {
    final id = bill.id;
    if (id == null) return;
    final context = this.context;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus tagihan?'),
        content: Text(
          '${bill.name} · ${formatRupiah(bill.amount)} akan dihapus permanen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: AppColors.dangerStrong,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(billRepositoryProvider).delete(id);
    ref.invalidate(billsProvider);
    await ref.read(notificationSettingsProvider.notifier).syncSchedules();
  }

  Future<void> _repeat(WidgetRef ref, Bill bill) async {
    await ref.read(billRepositoryProvider).add(bill.repeatNextMonth());
    ref.invalidate(billsProvider);
    await ref.read(notificationSettingsProvider.notifier).syncSchedules();
  }
}

class _AddBillButton extends StatelessWidget {
  const _AddBillButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      elevation: AppSizes.addElevation,
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        child: SizedBox(
          height: AppSizes.buttonSmall,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.add_rounded,
                  color: AppColors.onPrimary,
                  size: AppSizes.icon,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text('Tambah tagihan', style: AppTextStyles.buttonSmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.total,
    required this.label,
    this.lateCount,
    this.paidCount,
  });

  final int total;
  final String label;
  final int? lateCount;
  final int? paidCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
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
                Text(label, style: AppTextStyles.cardCaption),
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
          if (lateCount != null && lateCount! > 0)
            _Badge(
              text: '$lateCount terlewat',
              background: AppColors.dangerSoft,
              foreground: AppColors.danger,
            )
          else if (paidCount != null)
            _Badge(
              text: '$paidCount lunas',
              background: AppColors.primarySoft,
              foreground: AppColors.primaryDark,
            ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.text,
    required this.background,
    required this.foreground,
  });

  final String text;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs / 2,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadii.button),
      ),
      child: Text(
        text,
        style: AppTextStyles.smallStrong.copyWith(color: foreground),
      ),
    );
  }
}

class _BillCard extends StatelessWidget {
  const _BillCard({
    required this.bill,
    required this.today,
    required this.onPaid,
    required this.onDelete,
    required this.onEdit,
    required this.onRepeat,
  });

  final Bill bill;
  final DateTime today;
  final VoidCallback onPaid;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final VoidCallback onRepeat;

  @override
  Widget build(BuildContext context) {
    final days = bill.dueDate.difference(today).inDays;
    final late = !bill.paid && days < 0;
    final status = bill.paid
        ? 'Lunas'
        : days < 0
        ? 'Terlewat'
        : days == 0
        ? 'Hari ini'
        : 'H-$days';
    final statusBg = bill.paid
        ? AppColors.primarySoft
        : late
        ? AppColors.dangerSoft
        : days <= 3
        ? AppColors.warningBg
        : AppColors.infoSoft;
    final statusFg = bill.paid
        ? AppColors.primaryDark
        : late
        ? AppColors.danger
        : days <= 3
        ? AppColors.warningText
        : AppColors.info;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm + AppSpacing.xxs),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(
          color: late ? AppColors.dangerBorder : AppColors.border,
        ),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(bill.name, style: AppTextStyles.cardTitle),
                    const SizedBox(height: AppSpacing.xxs / 2),
                    Text(
                      bill.paid
                          ? 'Lunas ${formatTanggalBulan(bill.paidDate ?? bill.dueDate)}'
                          : 'Jatuh tempo ${formatTanggalBulan(bill.dueDate)}'
                                '${bill.monthlyRecurring ? ' · tiap bulan' : ''}',
                      style: AppTextStyles.small,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              _Badge(text: status, background: statusBg, foreground: statusFg),
              PopupMenuButton<String>(
                tooltip: 'Aksi tagihan',
                padding: EdgeInsets.zero,
                iconSize: AppSizes.iconSmall,
                onSelected: (value) {
                  if (value == 'edit') onEdit();
                  if (value == 'repeat') onRepeat();
                  if (value == 'delete') onDelete();
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'edit', child: Text('Ubah tagihan')),
                  PopupMenuItem(
                    value: 'repeat',
                    child: Text('Ulangi bulan depan'),
                  ),
                  PopupMenuItem(value: 'delete', child: Text('Hapus tagihan')),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: Text(
                  formatRupiah(bill.amount),
                  style: AppTextStyles.amountLarge,
                ),
              ),
              if (!bill.paid)
                SizedBox(
                  width: AppSizes.billAction,
                  height: AppSizes.tapTarget,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(AppSizes.tapTarget),
                      backgroundColor: AppColors.primarySoft,
                      foregroundColor: AppColors.primaryDark,
                      textStyle: AppTextStyles.smallStrong.copyWith(
                        color: AppColors.primaryDark,
                      ),
                    ),
                    onPressed: onPaid,
                    child: const Text('Tandai lunas'),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyBills extends StatelessWidget {
  const _EmptyBills({required this.paid});

  final bool paid;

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
            Icons.calendar_month_rounded,
            size: AppSizes.emptyIcon,
            color: AppColors.textFaint,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            paid ? 'Belum ada tagihan lunas.' : 'Tidak ada tagihan bulan ini.',
            textAlign: TextAlign.center,
            style: AppTextStyles.sectionTitle,
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            paid
                ? 'Tagihan yang sudah dibayar akan muncul di sini.'
                : 'Tambahkan tagihan agar jatuh temponya tidak terlewat.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMuted,
          ),
        ],
      ),
    );
  }
}
