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
import '../../../core/widgets/labeled_field.dart';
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
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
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
      _amountController.text = formatRupiahInput(expense.amount);
      _noteController.text = expense.note ?? '';
      _loading = false;
    });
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
      final originalTime = expense.createdAt;
      final createdAt = DateTime(
        base.year,
        base.month,
        base.day,
        originalTime.hour,
        originalTime.minute,
      );
      await ref
          .read(expenseRepositoryProvider)
          .updateExpense(
            Expense(
              id: expense.id,
              date: dateOnly(base),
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
    final now = ref.read(nowProvider)();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(2020),
      lastDate: dateOnly(now),
    );
    if (picked != null) setState(() => _date = dateOnly(picked));
  }

  Future<void> _delete() async {
    final expense = _expense;
    if (expense == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus catatan ini?'),
        content: Text(
          '${expense.note ?? expense.category}, '
          '${formatRupiah(expense.amount)}. Uang Aman Hari Ini akan dihitung '
          'ulang dan tindakan ini tidak bisa dibatalkan.',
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
        appBar: AppBar(title: const Text('Ubah catatan')),
        body: Center(child: Text(_error ?? 'Catatan tidak ditemukan.')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                0,
              ),
              child: SizedBox(
                height: AppSizes.header,
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => context.pop(),
                      tooltip: 'Kembali',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: AppSizes.iconButton,
                        minHeight: AppSizes.iconButton,
                      ),
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    Expanded(
                      child: Text(
                        'Ubah catatan',
                        style: AppTextStyles.pageTitle,
                      ),
                    ),
                    IconButton(
                      onPressed: _delete,
                      tooltip: 'Hapus catatan',
                      color: AppColors.dangerStrong,
                      icon: const Icon(Icons.delete_outline_rounded),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Column(
                        children: [
                          Text(
                            'Nominal',
                            style: AppTextStyles.label.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 320),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                              ),
                              decoration: const BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: AppColors.primary,
                                    width: AppSizes.stroke,
                                  ),
                                ),
                              ),
                              child: TextField(
                                controller: _amountController,
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                style: AppTextStyles.moneyDisplay,
                                inputFormatters: const [RupiahInputFormatter()],
                                onChanged: (value) => setState(
                                  () => _amount = parseRupiah(value),
                                ),
                                decoration: const InputDecoration(
                                  hintText: '0',
                                  prefixText: 'Rp ',
                                  prefixStyle: AppTextStyles.moneyCurrency,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  filled: false,
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Kategori',
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: ExpenseCategories.all
                          .map((category) {
                            return _CategoryChip(
                              label: category,
                              selected: _category == category,
                              onTap: () => setState(() => _category = category),
                            );
                          })
                          .toList(growable: false),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 7,
                          child: LabeledTextField(
                            label: 'Catatan',
                            controller: _noteController,
                            hint: 'Ojek pulang shift',
                            textInputAction: TextInputAction.done,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          flex: 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(bottom: AppSpacing.xs),
                                child: Text(
                                  'Tanggal',
                                  style: AppTextStyles.label,
                                ),
                              ),
                              InkWell(
                                onTap: _pickDate,
                                borderRadius: BorderRadius.circular(
                                  AppRadii.field,
                                ),
                                child: Container(
                                  height: AppSizes.input,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.sm,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(
                                      AppRadii.field,
                                    ),
                                    border: Border.all(
                                      color: AppColors.borderStrong,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          _date == null
                                              ? '-'
                                              : formatTanggalBulan(_date!),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTextStyles.input,
                                        ),
                                      ),
                                      const Icon(
                                        Icons.calendar_month_rounded,
                                        size: AppSizes.iconSmall,
                                        color: AppColors.textFaint,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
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
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.borderSoft)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PrimaryButton(
                    label: 'Simpan perubahan',
                    isLoading: _saving,
                    onPressed: _amount > 0 && _category != null ? _save : null,
                  ),
                  TextButton(
                    onPressed: _delete,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.danger,
                    ),
                    child: const Text('Hapus catatan'),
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

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSizes.tapTarget),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.borderStrong,
            ),
          ),
          child: Text(
            label,
            style: AppTextStyles.chip.copyWith(
              color: selected ? AppColors.onPrimary : AppColors.textBody,
            ),
          ),
        ),
      ),
    );
  }
}
