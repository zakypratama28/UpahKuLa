import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/params/expense_categories.dart';
import '../../../core/widgets/category_chip.dart';
import '../../../core/widgets/money_input.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/safe_amount_cards.dart';
import '../../home/viewmodel/home_viewmodel.dart';
import '../viewmodel/add_expense_viewmodel.dart';

class AddExpenseView extends ConsumerStatefulWidget {
  const AddExpenseView({super.key});

  @override
  ConsumerState<AddExpenseView> createState() => _AddExpenseViewState();
}

class _AddExpenseViewState extends ConsumerState<AddExpenseView> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final saved = await ref.read(addExpenseViewModelProvider.notifier).save();
    if (!mounted || !saved) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(addExpenseViewModelProvider);
    final home = ref.watch(homeViewModelProvider).value;
    final remainingAfter = home == null
        ? 0
        : math.max(0, home.plan.remainingToday - state.amount);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.screen),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: _close,
                          tooltip: 'Kembali',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: AppSizes.tapTarget,
                            minHeight: AppSizes.tapTarget,
                          ),
                          icon: const Icon(Icons.arrow_back_ios_new_rounded),
                        ),
                        const SizedBox(width: AppSpacing.xxs),
                        Expanded(
                          child: Text(
                            'Tiga ketukan: nominal, kategori, simpan',
                            style: AppTextStyles.label,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text('Catat pengeluaran', style: AppTextStyles.screenTitle),
                    const SizedBox(height: AppSpacing.lg),
                    MoneyInput(
                      controller: _amountController,
                      label: 'Nominal',
                      large: true,
                      autofocus: true,
                      onChanged: (value) {
                        ref
                            .read(addExpenseViewModelProvider.notifier)
                            .updateAmount(value);
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SoftSafeAmountCard(
                      label: 'Uang aman hari ini setelah dicatat',
                      amount: remainingAfter,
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
                              selected: state.category == category,
                              onTap: () {
                                FocusScope.of(context).unfocus();
                                ref
                                    .read(addExpenseViewModelProvider.notifier)
                                    .selectCategory(category);
                              },
                            );
                          })
                          .toList(growable: false),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text('Catatan (opsional)', style: AppTextStyles.label),
                    const SizedBox(height: AppSpacing.xs),
                    TextField(
                      controller: _noteController,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.done,
                      minLines: 1,
                      maxLines: 3,
                      style: AppTextStyles.input,
                      onChanged: (value) {
                        ref
                            .read(addExpenseViewModelProvider.notifier)
                            .updateNote(value);
                      },
                      decoration: const InputDecoration(
                        hintText: 'Makan siang di kantin',
                      ),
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
                    const SizedBox(height: AppSpacing.xxl),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                0,
                AppSpacing.screen,
                AppSpacing.xxl,
              ),
              child: PrimaryButton(
                label: 'Simpan',
                isLoading: state.isSaving,
                onPressed: state.isValid ? _save : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
