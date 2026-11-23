import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/params/expense_categories.dart';
import '../../../core/widgets/category_chip.dart';
import '../../../core/widgets/money_input.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../data/providers.dart';
import '../../../domain/models/expense.dart';
import '../../home/viewmodel/home_viewmodel.dart';

class EditExpenseView extends ConsumerStatefulWidget {
  const EditExpenseView({super.key, required this.id});

  final int id;

  @override
  ConsumerState<EditExpenseView> createState() => _EditExpenseViewState();
}

class _EditExpenseViewState extends ConsumerState<EditExpenseView> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  Expense? _expense;
  int _amount = 0;
  String? _category;
  DateTime? _date;
  TimeOfDay? _time;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final expense = await ref
        .read(expenseRepositoryProvider)
        .getExpense(widget.id);
    if (!mounted) return;
    if (expense == null) {
      setState(() {
        _loading = false;
        _error = 'Catatan tidak ditemukan.';
      });
      return;
    }
    setState(() {
      _expense = expense;
      _amount = expense.amount;
      _category = expense.category;
      _date = expense.date;
      _time = TimeOfDay.fromDateTime(expense.createdAt);
      _amountController.text = formatRupiahInput(expense.amount);
      _noteController.text = expense.note ?? '';
      _loading = false;
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final expense = _expense;
    if (expense == null || _amount <= 0 || _category == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final base = _date ?? expense.date;
      final time = _time ?? TimeOfDay.fromDateTime(expense.createdAt);
      final createdAt = DateTime(
        base.year,
        base.month,
        base.day,
        time.hour,
        time.minute,
      );
      await ref
          .read(expenseRepositoryProvider)
          .updateExpense(
            Expense(
              id: expense.id,
              date: base,
              amount: _amount,
              category: _category!,
              note: _noteController.text.trim().isEmpty
                  ? null
                  : _noteController.text.trim(),
              createdAt: createdAt,
            ),
          );
      ref.invalidate(allExpensesProvider);
      ref.invalidate(homeViewModelProvider);
      if (!mounted) return;
      context.pop();
    } on Object {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Perubahan belum tersimpan. Coba lagi.';
      });
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.now(),
    );
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _delete() async {
    final expense = _expense;
    if (expense == null) return;
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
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
            Text('Hapus catatan ini?', style: AppTextStyles.screenTitle),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Catatan akan dihapus permanen dan uang aman hari ini dihitung '
              'ulang.',
              style: AppTextStyles.body,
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
      ),
    );
    if (confirmed != true) return;
    final id = expense.id;
    if (id == null) return;
    await ref.read(expenseRepositoryProvider).deleteExpense(id);
    ref.invalidate(allExpensesProvider);
    ref.invalidate(homeViewModelProvider);
    if (!mounted) return;
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_expense == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ubah pengeluaran')),
        body: Center(child: Text(_error ?? 'Catatan tidak ditemukan.')),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.sm,
                AppSpacing.sm,
                AppSpacing.sm,
                0,
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    tooltip: 'Kembali',
                    icon: const Icon(Icons.arrow_back_ios_new_rounded),
                  ),
                  Expanded(
                    child: Text(
                      'Ubah pengeluaran',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.sectionTitle,
                    ),
                  ),
                  IconButton(
                    onPressed: _delete,
                    tooltip: 'Hapus catatan',
                    color: AppColors.danger,
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MoneyInput(
                      controller: _amountController,
                      label: 'Nominal',
                      onChanged: (value) => setState(() => _amount = value),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text('Kategori', style: AppTextStyles.label),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: ExpenseCategories.all
                          .map((category) {
                            return CategoryChip(
                              label: category,
                              selected: _category == category,
                              onTap: () => setState(() => _category = category),
                            );
                          })
                          .toList(growable: false),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text('Catatan', style: AppTextStyles.label),
                    const SizedBox(height: AppSpacing.xs),
                    TextField(
                      controller: _noteController,
                      textCapitalization: TextCapitalization.sentences,
                      maxLines: 3,
                      style: AppTextStyles.input,
                      decoration: const InputDecoration(
                        hintText: 'Catatan (opsional)',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: _PickerTile(
                            label: 'Tanggal',
                            value: _date == null
                                ? '-'
                                : formatTanggalSingkat(_date!),
                            icon: Icons.calendar_month_rounded,
                            onTap: _pickDate,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: _PickerTile(
                            label: 'Jam',
                            value: _time == null
                                ? '-'
                                : '${_time!.hour.toString().padLeft(2, '0')}'
                                      '.${_time!.minute.toString().padLeft(2, '0')}',
                            icon: Icons.schedule_rounded,
                            onTap: _pickTime,
                          ),
                        ),
                      ],
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        _error!,
                        style: AppTextStyles.small.copyWith(
                          color: AppColors.danger,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.xs,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: PrimaryButton(
                label: 'Simpan perubahan',
                isLoading: _saving,
                onPressed: _amount > 0 && _category != null ? _save : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.card),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: AppSizes.icon),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTextStyles.small),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.amount,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
