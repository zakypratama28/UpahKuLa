import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/date/calendar.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/format/tanggal.dart';
import '../../../data/providers.dart';
import '../../../domain/models/bill.dart';

class BillsView extends ConsumerWidget {
  const BillsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bills = ref.watch(billsProvider);

    return Scaffold(
      body: SafeArea(
        child: bills.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) =>
              const Center(child: Text('Tagihan belum bisa dimuat.')),
          data: (items) {
            final unpaid = items.where((bill) => !bill.paid).toList();
            final paid = items.where((bill) => bill.paid).toList();
            final unpaidTotal = unpaid.fold<int>(0, (sum, b) => sum + b.amount);
            final paidTotal = paid.fold<int>(0, (sum, b) => sum + b.amount);
            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.xxl,
              ),
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => context.pop(),
                      tooltip: 'Kembali',
                      icon: const Icon(Icons.arrow_back_ios_new_rounded),
                    ),
                    Expanded(
                      child: Text('Tagihan', style: AppTextStyles.screenTitle),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Expanded(
                      child: _SummaryCard(
                        label: 'Belum dibayar',
                        amount: unpaidTotal,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _SummaryCard(
                        label: 'Sudah lunas',
                        amount: paidTotal,
                        muted: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                if (items.isEmpty)
                  const _EmptyBills()
                else
                  for (final bill in [...unpaid, ...paid]) ...[
                    _BillRow(
                      bill: bill,
                      onPaid: () => _markPaid(ref, bill),
                      onDelete: () => _delete(ref, bill),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                const SizedBox(height: AppSpacing.md),
                OutlinedButton.icon(
                  onPressed: () => _addBill(context, ref),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Tambah tagihan'),
                ),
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
    await ref.read(billRepositoryProvider).markPaid(id, DateTime.now());
    ref.invalidate(billsProvider);
  }

  Future<void> _delete(WidgetRef ref, Bill bill) async {
    final id = bill.id;
    if (id == null) return;
    await ref.read(billRepositoryProvider).delete(id);
    ref.invalidate(billsProvider);
  }

  Future<void> _addBill(BuildContext context, WidgetRef ref) async {
    final result = await showModalBottomSheet<Bill>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => const _AddBillSheet(),
    );
    if (result == null) return;
    await ref.read(billRepositoryProvider).add(result);
    ref.invalidate(billsProvider);
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.amount,
    this.muted = false,
  });

  final String label;
  final int amount;
  final bool muted;

  @override
  Widget build(BuildContext context) {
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
          Text(label, style: AppTextStyles.cardCaption),
          const SizedBox(height: AppSpacing.xxs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatRupiah(amount),
              style: AppTextStyles.cardValue.copyWith(
                color: muted ? AppColors.textMuted : AppColors.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BillRow extends StatelessWidget {
  const _BillRow({
    required this.bill,
    required this.onPaid,
    required this.onDelete,
  });

  final Bill bill;
  final VoidCallback onPaid;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(DateTime.now());
    final days = bill.dueDate.difference(today).inDays;
    final late = !bill.paid && days < 0;
    final status = bill.paid
        ? 'Lunas'
        : late
        ? 'Terlambat ${-days} hari'
        : days == 0
        ? 'Jatuh tempo hari ini'
        : 'H-$days';
    final statusColor = bill.paid
        ? AppColors.primaryDark
        : late
        ? AppColors.danger
        : days <= 3
        ? AppColors.warningText
        : AppColors.textMuted;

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
          Row(
            children: [
              Expanded(
                child: Text(bill.name, style: AppTextStyles.cardHeading),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Text(
                  status,
                  style: AppTextStyles.small.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            bill.paid
                ? 'Dibayar ${formatTanggalSingkat(bill.paidDate ?? bill.dueDate)}'
                : 'Jatuh tempo ${formatTanggalSingkat(bill.dueDate)} · '
                      '${formatRupiah(bill.amount)}',
            style: AppTextStyles.bodyMuted,
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              if (!bill.paid)
                TextButton(
                  onPressed: onPaid,
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  child: const Text('Tandai lunas'),
                ),
              const Spacer(),
              PopupMenuButton<String>(
                tooltip: 'Aksi tagihan',
                onSelected: (value) {
                  if (value == 'delete') onDelete();
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'delete', child: Text('Hapus')),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyBills extends StatelessWidget {
  const _EmptyBills();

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
          Text('Belum ada tagihan.', style: AppTextStyles.sectionTitle),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Tambahkan tagihan agar jatuh temponya tidak terlewat.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMuted,
          ),
        ],
      ),
    );
  }
}

class _AddBillSheet extends StatefulWidget {
  const _AddBillSheet();

  @override
  State<_AddBillSheet> createState() => _AddBillSheetState();
}

class _AddBillSheetState extends State<_AddBillSheet> {
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  DateTime _dueDate = dateOnly(DateTime.now());
  bool _monthly = true;

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    final amount =
        int.tryParse(
          _amountController.text.replaceAll(RegExp(r'[^0-9]'), ''),
        ) ??
        0;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        AppSpacing.xl + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Tambah tagihan', style: AppTextStyles.screenTitle),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _nameController,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Nama tagihan',
              hintText: 'Listrik token',
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            inputFormatters: const [RupiahInputFormatter()],
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Nominal',
              prefixText: 'Rp ',
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          InkWell(
            onTap: _pickDate,
            borderRadius: BorderRadius.circular(AppRadii.card),
            child: InputDecorator(
              decoration: const InputDecoration(labelText: 'Jatuh tempo'),
              child: Row(
                children: [
                  Expanded(child: Text(formatTanggalSingkat(_dueDate))),
                  const Icon(Icons.calendar_month_rounded),
                ],
              ),
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Ulangi setiap bulan'),
            value: _monthly,
            onChanged: (value) => setState(() => _monthly = value),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            height: AppSizes.button,
            child: FilledButton(
              onPressed: amount <= 0 || _nameController.text.trim().isEmpty
                  ? null
                  : () => Navigator.of(context).pop(
                      Bill(
                        name: _nameController.text.trim(),
                        amount: amount,
                        dueDate: _dueDate,
                        monthlyRecurring: _monthly,
                        paid: false,
                      ),
                    ),
              child: const Text('Simpan tagihan'),
            ),
          ),
        ],
      ),
    );
  }
}
