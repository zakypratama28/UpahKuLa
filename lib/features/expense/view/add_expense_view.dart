import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/date/calendar.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/params/expense_categories.dart';
import '../../../core/widgets/category_chip.dart';
import '../../../core/widgets/labeled_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../home/viewmodel/home_viewmodel.dart';
import '../viewmodel/add_expense_viewmodel.dart';

class AddExpenseView extends StatefulWidget {
  const AddExpenseView({super.key});

  @override
  State<AddExpenseView> createState() => _AddExpenseViewState();
}

class _AddExpenseViewState extends State<AddExpenseView> {
  final _amountController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AddExpenseViewModel>().reset();
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final saved = await context.read<AddExpenseViewModel>().save();
    if (!mounted || !saved) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/beranda');
    }
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/beranda');
    }
  }

  Future<void> _pickDate() async {
    final viewModel = context.read<AddExpenseViewModel>();
    final state = viewModel.state;
    final today = viewModel.today;
    final picked = await showDatePicker(
      context: context,
      initialDate: state.date ?? today,
      firstDate: DateTime(2020),
      lastDate: today,
    );
    if (picked != null) viewModel.updateDate(picked);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<AddExpenseViewModel, HomeViewModel>(
      builder: (context, viewModel, homeViewModel, _) {
        final state = viewModel.state;
        final home = homeViewModel.state;
        final remainingAfter = home == null
            ? 0
            : math.max(0, home.plan.remainingToday - state.amount);
        final overLimit = home != null && state.amount > home.plan.dailyLimit;
        final today = viewModel.today;
        final date = state.date ?? today;
        final dateLabel = toDateKey(date) == toDateKey(today)
            ? 'Hari ini'
            : formatTanggalBulan(date);

        return Scaffold(
          backgroundColor: AppColors.surface,
          body: Form(
            key: _formKey,
            child: SafeArea(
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
                            onPressed: _close,
                            tooltip: 'Tutup',
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: AppSizes.iconButton,
                              minHeight: AppSizes.iconButton,
                            ),
                            icon: const Icon(Icons.close_rounded),
                          ),
                          Expanded(
                            child: Text(
                              'Catat pengeluaran',
                              style: AppTextStyles.pageTitle,
                            ),
                          ),
                          const SizedBox(width: AppSizes.iconButton),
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
                        AppSpacing.md,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Nominal',
                            style: AppTextStyles.label.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          TextFormField(
                            controller: _amountController,
                            autofocus: true,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.start,
                            style: AppTextStyles.moneyInput,
                            inputFormatters: const [RupiahInputFormatter()],
                            validator: (value) => parseRupiah(value ?? '') <= 0
                                ? 'Nominal harus lebih dari 0.'
                                : null,
                            onChanged: (value) {
                              viewModel.updateAmount(parseRupiah(value));
                            },
                            decoration: InputDecoration(
                              hintText: 'Masukkan nominal',
                              hintStyle: AppTextStyles.bodyMuted,
                              prefixText: 'Rp ',
                              prefixStyle: AppTextStyles.moneyCurrency,
                              filled: true,
                              fillColor: AppColors.surface,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.md,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadii.field,
                                ),
                                borderSide: const BorderSide(
                                  color: AppColors.borderStrong,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadii.field,
                                ),
                                borderSide: const BorderSide(
                                  color: AppColors.borderStrong,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadii.field,
                                ),
                                borderSide: const BorderSide(
                                  color: AppColors.primary,
                                  width: AppSizes.focusBorder,
                                ),
                              ),
                              errorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadii.field,
                                ),
                                borderSide: const BorderSide(
                                  color: AppColors.danger,
                                ),
                              ),
                              focusedErrorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadii.field,
                                ),
                                borderSide: const BorderSide(
                                  color: AppColors.danger,
                                  width: AppSizes.focusBorder,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          if (home != null)
                            Text(
                              overLimit
                                  ? 'Melewati batas '
                                        '${formatRupiah(home.plan.dailyLimit)}'
                                  : 'Masih di bawah batas '
                                        '${formatRupiah(home.plan.dailyLimit)}',
                              style: AppTextStyles.smallStrong.copyWith(
                                color: overLimit
                                    ? AppColors.danger
                                    : AppColors.primaryDark,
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
                                  return CategoryChip(
                                    label: category,
                                    selected: state.category == category,
                                    onTap: () {
                                      FocusScope.of(context).unfocus();
                                      viewModel.selectCategory(category);
                                    },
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
                                  label: 'Catatan (opsional)',
                                  controller: _noteController,
                                  hint: 'Makan siang',
                                  textInputAction: TextInputAction.done,
                                  onChanged: viewModel.updateNote,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                flex: 5,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Padding(
                                      padding: EdgeInsets.only(
                                        bottom: AppSpacing.xs,
                                      ),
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
                                                dateLabel,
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
                          if (state.error != null) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              state.error!,
                              style: AppTextStyles.small.copyWith(
                                color: AppColors.danger,
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.md),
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
                      border: Border(
                        top: BorderSide(color: AppColors.borderSoft),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PrimaryButton(
                          label: 'Simpan',
                          isLoading: state.isSaving,
                          onPressed: state.isValid ? _save : null,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Tersimpan di HP-mu dan berfungsi tanpa internet.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.small,
                        ),
                        if (home != null && state.amount > 0)
                          Text(
                            'Sisa uang aman setelah ini: '
                            '${formatRupiah(remainingAfter)}',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.small.copyWith(
                              color: AppColors.primaryDark,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
