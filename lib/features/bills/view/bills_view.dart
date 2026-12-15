import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/widgets/app_layout.dart';
import '../../../domain/models/bill.dart';
import '../viewmodel/bill_viewmodel.dart';

class BillsView extends StatefulWidget {
  const BillsView({super.key});

  @override
  State<BillsView> createState() => _BillsViewState();
}

class _BillsViewState extends State<BillsView> {
  bool _showPaid = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<BillViewModel>(
      builder: (context, viewModel, _) {
        if (viewModel.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (viewModel.error != null) {
          return const Scaffold(
            body: Center(child: Text('Tagihan belum bisa dimuat.')),
          );
        }
        final items = viewModel.bills;
        final today = viewModel.today;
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
        final total = visible.fold<int>(0, (sum, bill) => sum + bill.amount);
        return Scaffold(
          floatingActionButton: _AddBillButton(
            onPressed: () => context.push('/tagihan/baru'),
          ),
          body: SafeArea(
            bottom: false,
            child: ListView(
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
                      onPaid: () => _markPaid(viewModel, bill),
                      onDelete: () => _delete(viewModel, bill),
                      onRepeat: () => viewModel.repeatNextMonth(bill),
                      onEdit: () {
                        final id = bill.id;
                        if (id != null) context.push('/tagihan/$id');
                      },
                    ),
                    const SizedBox(height: AppSpacing.xs),
                  ],
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _markPaid(BillViewModel viewModel, Bill bill) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tandai tagihan lunas?'),
        content: Text(
          '${bill.name} · ${formatRupiah(bill.amount)} akan ditandai lunas '
          'dan otomatis dicatat sebagai pengeluaran.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Ya, tandai lunas'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await viewModel.markPaid(bill);
  }

  Future<void> _delete(BillViewModel viewModel, Bill bill) async {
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
    await viewModel.delete(bill);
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
