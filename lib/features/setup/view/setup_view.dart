import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/params/app_params.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/category_chip.dart';
import '../../../core/widgets/info_banner.dart';
import '../../../core/widgets/money_input.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/safe_amount_cards.dart';
import '../viewmodel/setup_viewmodel.dart';

class SetupView extends ConsumerStatefulWidget {
  const SetupView({super.key});

  @override
  ConsumerState<SetupView> createState() => _SetupViewState();
}

class _SetupViewState extends ConsumerState<SetupView> {
  final _salaryController = TextEditingController();
  final _paydayController = TextEditingController();
  final _kosController = TextEditingController();
  final _kirimanController = TextEditingController();
  final _cicilanController = TextEditingController();

  @override
  void dispose() {
    _salaryController.dispose();
    _paydayController.dispose();
    _kosController.dispose();
    _kirimanController.dispose();
    _cicilanController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final saved = await ref.read(setupViewModelProvider.notifier).save();
    if (!mounted) return;
    if (saved) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(setupViewModelProvider);
    final salaryError =
        _salaryController.text.isNotEmpty && !state.isSalaryValid
        ? 'Gaji harus lebih dari 0.'
        : null;
    final paydayError =
        _paydayController.text.isNotEmpty && !state.isPaydayValid
        ? 'Tanggal gajian harus antara 1 dan 31.'
        : null;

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
                          onPressed: () => context.go('/onboarding'),
                          tooltip: 'Kembali',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: AppSizes.tapTarget,
                            minHeight: AppSizes.tapTarget,
                          ),
                          icon: const Icon(Icons.arrow_back_ios_new_rounded),
                        ),
                        const SizedBox(width: AppSpacing.xxs),
                        Text('Sekitar 1 menit', style: AppTextStyles.label),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text('Atur gajianmu', style: AppTextStyles.screenTitle),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Cukup dua isian. Biaya tetap boleh diisi nanti.',
                      style: AppTextStyles.body,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    MoneyInput(
                      controller: _salaryController,
                      label: 'Gaji bersih per bulan',
                      errorText: salaryError,
                      onChanged: (value) {
                        ref
                            .read(setupViewModelProvider.notifier)
                            .updateSalary(value);
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: _paydayController,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      style: AppTextStyles.input,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(2),
                      ],
                      onChanged: (value) {
                        ref
                            .read(setupViewModelProvider.notifier)
                            .updatePayday(int.tryParse(value) ?? 0);
                      },
                      decoration: InputDecoration(
                        labelText: 'Tanggal gajian tiap bulan',
                        hintText: 'Tanggal 25',
                        suffixText: 'dari 31',
                        helperText:
                            'Tanggal 29-31 mengikuti hari terakhir bulan.',
                        helperMaxLines: 2,
                        errorText: paydayError,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text('Biaya tetap (opsional)', style: AppTextStyles.label),
                    const SizedBox(height: AppSpacing.xs),
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      child: Column(
                        children: [
                          _FixedCostRow(
                            label: 'Kos',
                            controller: _kosController,
                            onChanged: (value) => ref
                                .read(setupViewModelProvider.notifier)
                                .updateKos(value),
                          ),
                          const Divider(),
                          _FixedCostRow(
                            label: 'Kiriman keluarga',
                            controller: _kirimanController,
                            onChanged: (value) => ref
                                .read(setupViewModelProvider.notifier)
                                .updateKiriman(value),
                          ),
                          const Divider(),
                          _FixedCostRow(
                            label: 'Cicilan',
                            controller: _cicilanController,
                            onChanged: (value) => ref
                                .read(setupViewModelProvider.notifier)
                                .updateCicilan(value),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text('Tabungan dari gaji', style: AppTextStyles.label),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: AppParams.savingsOptions
                          .map((percent) {
                            return CategoryChip(
                              label: '$percent%',
                              selected: state.savingsPercent == percent,
                              onTap: () => ref
                                  .read(setupViewModelProvider.notifier)
                                  .updateSavingsPercent(percent),
                            );
                          })
                          .toList(growable: false),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SoftSafeAmountCard(
                      label: 'Uang Aman Harian',
                      amount: state.dailyAmount,
                      footnote: 'Setelah biaya tetap dan tabungan',
                      amountStyle: AppTextStyles.previewAmountLarge,
                    ),
                    if (state.daysRemaining > 0) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Dihitung untuk ${state.daysRemaining} hari sampai gajian.',
                        style: AppTextStyles.small,
                      ),
                    ],
                    if (state.isOverCommitted) ...[
                      const SizedBox(height: AppSpacing.sm),
                      const InfoBanner(
                        tone: InfoBannerTone.warning,
                        icon: Icons.warning_amber_rounded,
                        message:
                            'Biaya tetap dan tabungan menghabiskan gaji. '
                            'Uang Aman Harian menjadi Rp0.',
                      ),
                    ],
                    if (state.saveError != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        state.saveError!,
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
                label: 'Mulai',
                isLoading: state.isSaving,
                onPressed: state.canSubmit ? _save : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FixedCostRow extends StatelessWidget {
  const _FixedCostRow({
    required this.label,
    required this.controller,
    required this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: AppTextStyles.bodyStrong)),
        Expanded(
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.right,
            style: AppTextStyles.amount,
            inputFormatters: const [RupiahInputFormatter()],
            onChanged: (value) => onChanged(parseRupiah(value)),
            decoration: const InputDecoration(
              hintText: 'Rp0',
              prefixText: 'Rp ',
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
            ),
          ),
        ),
      ],
    );
  }
}
