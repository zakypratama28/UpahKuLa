import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/format/persen.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/widgets/app_layout.dart';
import '../../../core/widgets/labeled_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../domain/calculators/loan_cost.dart';
import '../../home/viewmodel/home_viewmodel.dart';
import '../viewmodel/loan_form_viewmodel.dart';

class CalculatorView extends StatefulWidget {
  const CalculatorView({super.key});

  @override
  State<CalculatorView> createState() => _CalculatorViewState();
}

class _CalculatorViewState extends State<CalculatorView> {
  final _principalController = TextEditingController();
  final _totalController = TextEditingController();
  final _tenorController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final form = context.read<LoanCalcViewModel>().state;
    if (form.principal > 0) {
      _principalController.text = formatRupiahInput(form.principal);
    }
    if (form.totalRepayment > 0) {
      _totalController.text = formatRupiahInput(form.totalRepayment);
    }
    if (form.tenorDays > 0) {
      _tenorController.text = '${form.tenorDays}';
    }
  }

  @override
  void dispose() {
    _principalController.dispose();
    _totalController.dispose();
    _tenorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<LoanCalcViewModel, HomeViewModel>(
      builder: (context, controller, home, _) {
        final form = controller.state;
        final safeDaily = home.state?.plan.dailyLimit ?? 0;
        final result = form.result(safeDaily);
        final error = _validationMessage(form, result);

        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.xxl,
              ),
              children: [
                AppPageHeader(
                  title: 'Kalkulator Biaya Pinjaman',
                  onBack: () => context.pop(),
                ),
                const SizedBox(height: AppSpacing.sm),
                LabeledMoneyField(
                  label: 'Jumlah pinjaman',
                  controller: _principalController,
                  onChanged: controller.updatePrincipal,
                ),
                const SizedBox(height: AppSpacing.md),
                LabeledMoneyField(
                  label: 'Total yang harus dikembalikan',
                  controller: _totalController,
                  onChanged: controller.updateTotalRepayment,
                ),
                const SizedBox(height: AppSpacing.md),
                LabeledNumberField(
                  label: 'Tenor',
                  controller: _tenorController,
                  suffixText: 'hari',
                  maxLength: 4,
                  onChanged: (value) =>
                      controller.updateTenor(int.tryParse(value) ?? 0),
                ),
                const SizedBox(height: AppSpacing.md),
                _ResultCard(form: form, result: result),
                if (error != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    error,
                    style: AppTextStyles.small.copyWith(
                      color: AppColors.danger,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm + AppSpacing.xxs),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(AppRadii.card),
                  ),
                  child: Text(
                    'Sebelum lanjut, cek dulu apakah penyedianya terdaftar di OJK.',
                    style: AppTextStyles.smallStrong.copyWith(
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                  label: 'Cek Legalitas',
                  onPressed: () => context.push('/legalitas'),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Hitungan ini ilustrasi, bukan angka resmi penyedia pinjaman.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.small,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String? _validationMessage(LoanFormState form, LoanCost? result) {
    if (form.principal <= 0 &&
        form.totalRepayment <= 0 &&
        form.tenorDays <= 0) {
      return null;
    }
    if (form.principal <= 0) return 'Jumlah pinjaman harus lebih dari 0.';
    if (form.totalRepayment < form.principal) {
      return 'Total pengembalian tidak boleh lebih kecil dari pokok.';
    }
    if (form.tenorDays <= 0) return 'Tenor harus lebih dari 0 hari.';
    if (result == null) return 'Periksa kembali angka yang kamu isi.';
    return null;
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.form, required this.result});

  final LoanFormState form;
  final LoanCost? result;

  @override
  Widget build(BuildContext context) {
    final loan = result;
    if (loan == null) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.hero),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Biaya total pinjaman', style: AppTextStyles.cardCaption),
            const SizedBox(height: AppSpacing.xxs),
            Text('Isi data di atas', style: AppTextStyles.bodyMuted),
          ],
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.hero),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.xxs),
          Text('Biaya total pinjaman', style: AppTextStyles.cardCaption),
          const SizedBox(height: AppSpacing.xxs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatRupiah(loan.totalCost),
              style: AppTextStyles.resultCost,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _ResultRow(
            label: 'Biaya dari pokok',
            value:
                '${formatPersen(loan.costPercent)} dalam '
                '${form.tenorDays} hari',
          ),
          _ResultRow(
            label: 'Setara per tahun (sederhana)',
            value: 'sekitar ${formatPersen(loan.annualSimplePercent)}',
          ),
          if (loan.hasSafeDays)
            _ResultRow(
              label: 'Pembayaran ${formatRupiah(loan.totalRepayment)} setara',
              value:
                  '${formatAngkaDesimal(loan.safeDays, desimal: 1)} '
                  'hari Uang Aman',
            ),
        ],
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.borderSoft)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: AppTextStyles.bodyMuted)),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppTextStyles.smallStrong.copyWith(color: AppColors.text),
            ),
          ),
        ],
      ),
    );
  }
}
