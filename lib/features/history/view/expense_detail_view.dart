import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/widgets/app_layout.dart';
import '../../../core/widgets/category_mark.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../domain/models/expense.dart';
import '../../expense/viewmodel/expense_viewmodel.dart';
import '../../home/viewmodel/home_viewmodel.dart';
import 'expense_delete.dart';

class ExpenseDetailView extends StatelessWidget {
  const ExpenseDetailView({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context) {
    return Consumer2<ExpenseViewModel, HomeViewModel>(
      builder: (context, expenses, home, _) {
        if (expenses.isLoading) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: SafeArea(child: Center(child: CircularProgressIndicator())),
          );
        }
        final item = expenses.findById(id);
        if (item == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            body: SafeArea(
              child: Center(
                child: Text(
                  'Catatan tidak ditemukan.',
                  style: AppTextStyles.body,
                ),
              ),
            ),
          );
        }
        return _Body(expense: item, expenses: expenses, home: home.state);
      },
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.expense, required this.expenses, this.home});

  final Expense expense;
  final ExpenseViewModel expenses;
  final HomeState? home;

  @override
  Widget build(BuildContext context) {
    final remaining = home?.plan;
    final title = (expense.note == null || expense.note!.trim().isEmpty)
        ? expense.category
        : expense.note!;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          children: [
            AppPageHeader(title: 'Detail catatan', onBack: () => context.pop()),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadii.hero),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  CategoryMark(
                    category: expense.category,
                    size: AppSizes.iconHero,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.cardTitle,
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    formatRupiah(expense.amount),
                    style: AppTextStyles.moneyDisplay,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadii.card),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _DetailRow(label: 'Kategori', value: expense.category),
                  _DetailRow(
                    label: 'Tanggal',
                    value:
                        '${formatTanggalPanjang(expense.date)} '
                        '${expense.date.year}',
                    showDivider: true,
                  ),
                  _DetailRow(
                    label: 'Waktu dicatat',
                    value: formatJam(expense.createdAt),
                    showDivider: true,
                  ),
                  _DetailRow(
                    label: 'Catatan',
                    value:
                        (expense.note == null || expense.note!.trim().isEmpty)
                        ? '-'
                        : expense.note!,
                    showDivider: true,
                  ),
                ],
              ),
            ),
            if (remaining != null) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(AppRadii.card),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Sisa batas hari ini',
                        style: AppTextStyles.smallStrong.copyWith(
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                    Text(
                      formatRupiah(remaining.remainingToday),
                      style: AppTextStyles.amount.copyWith(
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: 'Ubah catatan',
              onPressed: () => context.push('/riwayat/${expense.id}/ubah'),
            ),
            const SizedBox(height: AppSpacing.xs),
            SecondaryButton(
              label: 'Hapus catatan',
              onPressed: () async {
                final confirmed = await confirmDeleteExpense(context, expense);
                if (!confirmed || !context.mounted) return;
                await deleteExpenseWithUndo(context, expenses, expense);
                if (context.mounted) context.pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.showDivider = false,
  });

  final String label;
  final String value;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(top: BorderSide(color: AppColors.borderSoft))
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 3, child: Text(label, style: AppTextStyles.bodyMuted)),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            flex: 5,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppTextStyles.bodyStrong,
            ),
          ),
        ],
      ),
    );
  }
}
