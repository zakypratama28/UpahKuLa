import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/params/expense_categories.dart';
import '../../../core/widgets/category_chip.dart';
import '../../../core/widgets/primary_button.dart';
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

  void _appendDigits(String digits) {
    final current = parseRupiah(_amountController.text);
    final next = int.tryParse('$current$digits') ?? current;
    _setAmount(next);
  }

  void _backspace() {
    final current = parseRupiah(_amountController.text);
    final next = current ~/ 10;
    _setAmount(next);
  }

  void _setAmount(int value) {
    _amountController.text = value == 0 ? '' : formatRupiahInput(value);
    _amountController.selection = TextSelection.collapsed(
      offset: _amountController.text.length,
    );
    ref.read(addExpenseViewModelProvider.notifier).updateAmount(value);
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
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: _close,
                          tooltip: 'Tutup',
                          icon: const Icon(Icons.close_rounded),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: AppSizes.tapTarget,
                            minHeight: AppSizes.tapTarget,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'Catat pengeluaran',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.sectionTitle,
                          ),
                        ),
                        const SizedBox(width: AppSizes.tapTarget),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text('Nominal', style: AppTextStyles.cardCaption),
                    const SizedBox(height: AppSpacing.xxs),
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 300),
                        child: TextField(
                          controller: _amountController,
                          autofocus: true,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.heroAmount.copyWith(
                            color: AppColors.text,
                          ),
                          inputFormatters: const [RupiahInputFormatter()],
                          onChanged: (value) {
                            ref
                                .read(addExpenseViewModelProvider.notifier)
                                .updateAmount(parseRupiah(value));
                          },
                          decoration: const InputDecoration(
                            hintText: '0',
                            prefixText: 'Rp ',
                            prefixStyle: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textMuted,
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ),
                    Text(
                      'Sisa uang aman hari ini setelah ini: '
                      '${formatRupiah(remainingAfter)}',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.link.copyWith(
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Kategori', style: AppTextStyles.label),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Wrap(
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
                                      .read(
                                        addExpenseViewModelProvider.notifier,
                                      )
                                      .selectCategory(category);
                                },
                              );
                            })
                            .toList(growable: false),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      controller: _noteController,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.done,
                      minLines: 1,
                      maxLines: 1,
                      style: AppTextStyles.input,
                      onChanged: (value) {
                        ref
                            .read(addExpenseViewModelProvider.notifier)
                            .updateNote(value);
                      },
                      decoration: const InputDecoration(
                        hintText: 'Catatan (opsional)',
                        isDense: true,
                      ),
                    ),
                    if (state.error != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        state.error!,
                        style: AppTextStyles.small.copyWith(
                          color: AppColors.danger,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xs),
                    _Keypad(onDigit: _appendDigits, onBackspace: _backspace),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.xs,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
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

class _Keypad extends StatelessWidget {
  const _Keypad({required this.onDigit, required this.onBackspace});

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;

  static const _rows = <List<String>>[
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    ['000', '0', '⌫'],
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: _rows
          .map((row) {
            return Row(
              children: row
                  .map((label) {
                    final isBackspace = label == '⌫';
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: SizedBox(
                          height: 44,
                          child: TextButton(
                            onPressed: isBackspace
                                ? onBackspace
                                : () => onDigit(label),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.text,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadii.button,
                                ),
                              ),
                            ),
                            child: isBackspace
                                ? const Icon(
                                    Icons.backspace_outlined,
                                    size: AppSizes.icon,
                                  )
                                : Text(
                                    label,
                                    style: AppTextStyles.amount.copyWith(
                                      fontSize: 18,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    );
                  })
                  .toList(growable: false),
            );
          })
          .toList(growable: false),
    );
  }
}
