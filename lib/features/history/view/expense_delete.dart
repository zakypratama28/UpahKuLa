import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/format/rupiah.dart';
import '../../../data/providers.dart';
import '../../home/viewmodel/home_viewmodel.dart';
import '../../../domain/models/expense.dart';

/// Hapus catatan lalu tampilkan tombol "Batalkan" selama 5 detik.
Future<void> deleteExpenseWithUndo(
  BuildContext context,
  WidgetRef ref,
  Expense expense,
) async {
  final id = expense.id;
  if (id == null) return;
  await ref.read(expenseRepositoryProvider).deleteExpense(id);
  ref.invalidate(allExpensesProvider);
  ref.invalidate(homeViewModelProvider);
  if (!context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: const Text('Catatan dihapus'),
      duration: const Duration(seconds: 5),
      action: SnackBarAction(
        label: 'Batalkan',
        onPressed: () async {
          await ref
              .read(expenseRepositoryProvider)
              .addExpense(
                Expense(
                  date: expense.date,
                  amount: expense.amount,
                  category: expense.category,
                  note: expense.note,
                  createdAt: expense.createdAt,
                ),
              );
          ref.invalidate(allExpensesProvider);
          ref.invalidate(homeViewModelProvider);
        },
      ),
    ),
  );
}

/// Lembar konfirmasi hapus, dipakai Riwayat dan Detail catatan.
Future<bool> confirmDeleteExpense(BuildContext context, Expense expense) async {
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
          Container(
            width: AppSizes.iconButton,
            height: AppSizes.iconButton,
            decoration: const BoxDecoration(
              color: AppColors.dangerSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.danger,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Hapus catatan ini?', style: AppTextStyles.sheetTitle),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${expense.note ?? expense.category}, '
            '${formatRupiah(expense.amount)}. Uang Aman Hari Ini akan '
            'dihitung ulang. Kamu bisa membatalkan lewat pesan singkat '
            'selama 5 detik.',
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
                    backgroundColor: AppColors.dangerStrong,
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
  return confirmed == true;
}
