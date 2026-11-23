import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/params/app_params.dart';
import '../../../core/widgets/info_banner.dart';
import '../../../core/widgets/money_input.dart';
import '../../../core/widgets/primary_button.dart';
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
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.lg,
                AppSpacing.screen,
                AppSpacing.xs,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(child: _ProgressSegment(active: true)),
                      const SizedBox(width: 6),
                      const Expanded(child: _ProgressSegment(active: true)),
                      const SizedBox(width: 6),
                      const Expanded(child: _ProgressSegment(active: false)),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Setup 1 menit',
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Atur siklus gajianmu',
                    style: AppTextStyles.screenTitle,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Biaya tetap boleh diisi nanti. Gaji dan tanggal gajian '
                    'sudah cukup untuk mulai.',
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.sm,
                  AppSpacing.screen,
                  AppSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                    Text('Pola gajian', style: AppTextStyles.label),
                    const SizedBox(height: AppSpacing.xs),
                    _PatternSelector(
                      value: state.payPattern,
                      onChanged: (value) => ref
                          .read(setupViewModelProvider.notifier)
                          .updatePayPattern(value),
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
                        labelText: 'Tanggal gajian',
                        hintText: 'Tanggal 28 setiap bulan',
                        suffixText: 'dari 31',
                        helperText:
                            'Tanggal 29-31 mengikuti hari terakhir bulan.',
                        helperMaxLines: 2,
                        errorText: paydayError,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text.rich(
                      TextSpan(
                        text: 'Biaya tetap bulanan ',
                        style: AppTextStyles.label,
                        children: [
                          TextSpan(
                            text: '(opsional)',
                            style: AppTextStyles.label.copyWith(
                              color: AppColors.textMuted,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _FixedCostField(
                            label: 'Kos',
                            controller: _kosController,
                            onChanged: (value) => ref
                                .read(setupViewModelProvider.notifier)
                                .updateKos(value),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: _FixedCostField(
                            label: 'Kirim keluarga',
                            controller: _kirimanController,
                            onChanged: (value) => ref
                                .read(setupViewModelProvider.notifier)
                                .updateKiriman(value),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: _FixedCostField(
                            label: 'Cicilan',
                            controller: _cicilanController,
                            onChanged: (value) => ref
                                .read(setupViewModelProvider.notifier)
                                .updateCicilan(value),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text('Tabungan dari gaji', style: AppTextStyles.label),
                    const SizedBox(height: AppSpacing.xs),
                    _SavingsSelector(
                      value: state.savingsPercent,
                      onChanged: (value) => ref
                          .read(setupViewModelProvider.notifier)
                          .updateSavingsPercent(value),
                    ),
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
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.sm,
                AppSpacing.screen,
                AppSpacing.xl,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Uang aman per hari',
                              style: AppTextStyles.cardCaption,
                            ),
                            if (state.daysRemaining > 0)
                              Text(
                                'Dihitung untuk ${state.daysRemaining} hari '
                                'sampai gajian.',
                                style: AppTextStyles.small,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            formatRupiah(state.dailyAmount),
                            style: AppTextStyles.previewAmountLarge,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  PrimaryButton(
                    label: 'Mulai',
                    isLoading: state.isSaving,
                    onPressed: state.canSubmit ? _save : null,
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

class _ProgressSegment extends StatelessWidget {
  const _ProgressSegment({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 4,
      decoration: BoxDecoration(
        color: active ? AppColors.primary : AppColors.borderStrong,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
    );
  }
}

class _PatternSelector extends StatelessWidget {
  const _PatternSelector({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  static const _options = <(String, String)>[
    ('monthly', 'Sekali sebulan'),
    ('twice', 'Dua kali'),
    ('weekly', 'Mingguan'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.border,
        borderRadius: BorderRadius.circular(AppRadii.button),
      ),
      child: Row(
        children: _options
            .map((option) {
              final selected = value == option.$1;
              return Expanded(
                child: InkWell(
                  onTap: () => onChanged(option.$1),
                  borderRadius: BorderRadius.circular(AppRadii.chip),
                  child: Container(
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.surface
                          : AppColors.transparent,
                      borderRadius: BorderRadius.circular(AppRadii.chip),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: AppColors.text.withValues(alpha: 0.08),
                                blurRadius: 4,
                                offset: const Offset(0, 1),
                              ),
                            ]
                          : null,
                    ),
                    child: Text(
                      option.$2,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.label.copyWith(
                        color: selected
                            ? AppColors.primaryDark
                            : AppColors.textMuted,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              );
            })
            .toList(growable: false),
      ),
    );
  }
}

class _SavingsSelector extends StatelessWidget {
  const _SavingsSelector({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: AppParams.savingsOptions
          .map((percent) {
            final selected = percent == value;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: percent == AppParams.savingsOptions.last
                      ? 0
                      : AppSpacing.xs,
                ),
                child: InkWell(
                  onTap: () => onChanged(percent),
                  borderRadius: BorderRadius.circular(AppRadii.button),
                  child: Container(
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.primarySoft
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadii.button),
                      border: Border.all(
                        color: selected
                            ? AppColors.primary
                            : AppColors.borderStrong,
                      ),
                    ),
                    child: Text(
                      '$percent%',
                      style: AppTextStyles.label.copyWith(
                        color: selected
                            ? AppColors.primaryDark
                            : AppColors.text,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            );
          })
          .toList(growable: false),
    );
  }
}

class _FixedCostField extends StatelessWidget {
  const _FixedCostField({
    required this.label,
    required this.controller,
    required this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.cardCaption),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.right,
          style: AppTextStyles.amount,
          inputFormatters: const [RupiahInputFormatter()],
          onChanged: (value) => onChanged(parseRupiah(value)),
          decoration: const InputDecoration(
            hintText: 'Rp0',
            prefixText: 'Rp ',
            isDense: true,
            contentPadding: EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.sm,
            ),
          ),
        ),
      ],
    );
  }
}
