import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/params/app_params.dart';
import '../../../core/widgets/labeled_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../data/providers.dart';
import '../../../domain/models/fixed_cost.dart';
import '../../../domain/models/pay_profile.dart';
import '../viewmodel/setup_viewmodel.dart';

class SetupView extends ConsumerStatefulWidget {
  const SetupView({super.key, this.editMode = false, this.step = 1});

  final bool editMode;
  final int step;

  @override
  ConsumerState<SetupView> createState() => _SetupViewState();
}

class _SetupViewState extends ConsumerState<SetupView> {
  final _salaryController = TextEditingController();
  final _paydayController = TextEditingController();
  final _secondPaydayController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  late int _step = widget.step - 1;

  @override
  void didUpdateWidget(SetupView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.step != widget.step) {
      _step = widget.step - 1;
    }
  }

  @override
  void initState() {
    super.initState();
    if (!widget.editMode) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final profile = ref.read(payProfileProvider);
      if (profile == null) return;
      if (ref.read(setupViewModelProvider).salary > 0) return;
      _salaryController.text = formatRupiahInput(profile.salary);
      _paydayController.text = '${profile.payday}';
      _secondPaydayController.text = '${profile.secondPayday}';
      final notifier = ref.read(setupViewModelProvider.notifier)
        ..updateSalary(profile.salary)
        ..updatePattern(profile.pattern)
        ..updatePayday(profile.payday)
        ..updateSecondPayday(profile.secondPayday)
        ..updateSavingsPercent(profile.savingsPercent);
      ref.read(settingsRepositoryProvider).watchFixedCosts().first.then((
        costs,
      ) {
        if (!mounted || costs.isEmpty) return;
        notifier.replaceFixedCosts(costs);
      });
    });
  }

  @override
  void dispose() {
    _salaryController.dispose();
    _paydayController.dispose();
    _secondPaydayController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final saved = await ref.read(setupViewModelProvider.notifier).save();
    if (!mounted || !saved) return;
    if (widget.editMode) {
      context.pop();
      return;
    }
    final asked = ref
        .read(settingsRepositoryProvider)
        .notificationPermissionAsked;
    context.go(asked ? '/beranda' : '/izin');
  }

  Future<void> _editFixedCost(int? index) async {
    final state = ref.read(setupViewModelProvider);
    final existing = index == null ? null : state.fixedCosts[index];
    final result = await showModalBottomSheet<_FixedCostResult>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) =>
          _FixedCostSheet(initial: existing, canDelete: index != null),
    );
    if (result == null) return;
    if (result.delete) {
      ref.read(setupViewModelProvider.notifier).removeFixedCost(index!);
      return;
    }
    ref
        .read(setupViewModelProvider.notifier)
        .upsertFixedCost(index: index, cost: result.cost!);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(setupViewModelProvider);

    return Scaffold(
      body: Form(
        key: _formKey,
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.lg,
                    AppSpacing.xl,
                    AppSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (_step > 0 || widget.editMode)
                            IconButton(
                              onPressed: () {
                                if (_step > 0) {
                                  context.go(
                                    widget.editMode
                                        ? '/setup/1?ubah=1'
                                        : '/setup/1',
                                  );
                                } else {
                                  context.pop();
                                }
                              },
                              tooltip: 'Kembali',
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: AppSizes.iconButton,
                                minHeight: AppSizes.iconButton,
                              ),
                              icon: const Icon(
                                Icons.chevron_left_rounded,
                                size: AppSizes.iconLarge,
                              ),
                            ),
                          Expanded(
                            child: Text(
                              widget.editMode
                                  ? 'Langkah ${_step + 1} dari 2'
                                  : 'Langkah ${_step + 1} dari 2 · kurang dari 2 menit',
                              style: AppTextStyles.label.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        _step == 0
                            ? 'Atur siklus gajian'
                            : 'Biaya tetap dan tabungan',
                        style: AppTextStyles.screenTitle,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      if (_step == 1)
                        Text(
                          'Biaya ini dipotong dulu, sisanya dibagi rata per hari.',
                          style: AppTextStyles.bodyMuted,
                        ),
                      const SizedBox(height: AppSpacing.md),
                      if (_step == 0) ...[
                        LabeledMoneyField(
                          label: 'Gaji bersih per bulan',
                          controller: _salaryController,
                          validator: (value) => parseRupiah(value ?? '') <= 0
                              ? 'Gaji harus lebih dari 0.'
                              : null,
                          helperText:
                              '${AppParams.umkLabel}: '
                              '${formatRupiah(AppParams.umkAmount)}. '
                              'Ubah sesuai slip gajimu.',
                          onChanged: (value) {
                            ref
                                .read(setupViewModelProvider.notifier)
                                .updateSalary(value);
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),
                        const AppFieldLabel('Pola gajian'),
                        _PatternSelector(
                          pattern: state.pattern,
                          onSelected: (value) => ref
                              .read(setupViewModelProvider.notifier)
                              .updatePattern(value),
                        ),
                        if (state.pattern == PayPattern.twiceMonthly) ...[
                          const SizedBox(height: AppSpacing.md),
                          LabeledNumberField(
                            label: 'Tanggal gajian kedua',
                            controller: _secondPaydayController,
                            hint: '15',
                            suffixText: 'dari 31',
                            helperText:
                                'Dua kali sebulan, misalnya tanggal 25 dan 10.',
                            maxLength: 2,
                            onChanged: (value) => ref
                                .read(setupViewModelProvider.notifier)
                                .updateSecondPayday(int.tryParse(value) ?? 0),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        LabeledNumberField(
                          label: state.pattern == PayPattern.weekly
                              ? 'Hari gajian'
                              : 'Tanggal gajian',
                          controller: _paydayController,
                          hint: state.pattern == PayPattern.weekly ? '1' : '30',
                          suffixText: state.pattern == PayPattern.weekly
                              ? 'Senin-Minggu (1-7)'
                              : 'dari 31',
                          helperText: state.pattern == PayPattern.weekly
                              ? '1 = Senin, 7 = Minggu.'
                              : 'Tanggal 29-31 mengikuti hari terakhir bulan.',
                          validator: (value) {
                            final day = int.tryParse(value ?? '') ?? 0;
                            return state.pattern == PayPattern.weekly
                                ? (day < 1 || day > 7
                                      ? 'Hari gajian harus antara 1 dan 7.'
                                      : null)
                                : (day < 1 || day > 31
                                      ? 'Tanggal gajian harus antara 1 dan 31.'
                                      : null);
                          },
                          maxLength: state.pattern == PayPattern.weekly ? 1 : 2,
                          onChanged: (value) {
                            ref
                                .read(setupViewModelProvider.notifier)
                                .updatePayday(int.tryParse(value) ?? 0);
                          },
                        ),
                      ],
                      if (_step == 1) ...[
                        const AppFieldLabel('Biaya tetap per bulan'),
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(AppRadii.card),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            children: [
                              if (state.fixedCosts.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.all(AppSpacing.md),
                                  child: Text(
                                    'Belum ada biaya tetap. Tambahkan bila ada.',
                                    style: AppTextStyles.bodyMuted,
                                  ),
                                )
                              else
                                for (
                                  var index = 0;
                                  index < state.fixedCosts.length;
                                  index++
                                )
                                  _FixedCostRow(
                                    cost: state.fixedCosts[index],
                                    showDivider: index > 0,
                                    onTap: () => _editFixedCost(index),
                                  ),
                              InkWell(
                                onTap: () => _editFixedCost(null),
                                borderRadius: const BorderRadius.vertical(
                                  bottom: Radius.circular(AppRadii.card),
                                ),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(AppSpacing.sm),
                                  decoration: BoxDecoration(
                                    border: state.fixedCosts.isEmpty
                                        ? null
                                        : const Border(
                                            top: BorderSide(
                                              color: AppColors.borderSoft,
                                            ),
                                          ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.add_rounded,
                                        color: AppColors.primary,
                                        size: AppSizes.iconSmall,
                                      ),
                                      const SizedBox(width: AppSpacing.xxs),
                                      Text(
                                        'Tambah biaya',
                                        style: AppTextStyles.link,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        const AppFieldLabel('Tabungan dari gaji'),
                        _SavingsSelector(
                          value: state.savingsPercent,
                          onChanged: (value) => ref
                              .read(setupViewModelProvider.notifier)
                              .updateSavingsPercent(value),
                        ),
                        if (state.isOverCommitted) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Biaya tetap dan tabungan menghabiskan gaji. '
                            'Uang Aman Harian menjadi Rp0.',
                            style: AppTextStyles.small.copyWith(
                              color: AppColors.danger,
                            ),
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
                    ],
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.sm,
                  AppSpacing.xl,
                  AppSpacing.lg,
                ),
                color: AppColors.background,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(AppRadii.button),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Uang Aman Harian',
                              style: AppTextStyles.bodyStrong.copyWith(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Text(
                                formatRupiah(state.dailyAmount),
                                style: AppTextStyles.previewAmount.copyWith(
                                  color: AppColors.primaryDark,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    PrimaryButton(
                      label: _step == 0
                          ? 'Lanjut'
                          : widget.editMode
                          ? 'Simpan perubahan'
                          : 'Mulai pakai',
                      isLoading: state.isSaving,
                      onPressed: _step == 0
                          ? () {
                              if (!_validateStepOne()) return;
                              context.go(
                                widget.editMode
                                    ? '/setup/2?ubah=1'
                                    : '/setup/2',
                              );
                            }
                          : (state.canSubmit ? _save : null),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _validateStepOne() {
    return _formKey.currentState?.validate() ?? false;
  }
}

class _PatternSelector extends StatelessWidget {
  const _PatternSelector({required this.pattern, required this.onSelected});

  final PayPattern pattern;
  final ValueChanged<PayPattern> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxs),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadii.button),
      ),
      child: Row(
        children: [
          _PatternItem(
            label: 'Sebulan sekali',
            selected: pattern == PayPattern.monthly,
            onTap: () => onSelected(PayPattern.monthly),
          ),
          _PatternItem(
            label: 'Dua kali',
            selected: pattern == PayPattern.twiceMonthly,
            onTap: () => onSelected(PayPattern.twiceMonthly),
          ),
          _PatternItem(
            label: 'Mingguan',
            selected: pattern == PayPattern.weekly,
            onTap: () => onSelected(PayPattern.weekly),
          ),
        ],
      ),
    );
  }
}

class _PatternItem extends StatelessWidget {
  const _PatternItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.field),
        child: Container(
          height: AppSizes.tapTarget,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.surface : AppColors.transparent,
            borderRadius: BorderRadius.circular(AppRadii.field),
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.chip.copyWith(
              color: selected ? AppColors.primary : AppColors.textFaint,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _FixedCostRow extends StatelessWidget {
  const _FixedCostRow({
    required this.cost,
    required this.showDivider,
    required this.onTap,
  });

  final FixedCost cost;
  final bool showDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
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
          children: [
            Expanded(child: Text(cost.name, style: AppTextStyles.bodyStrong)),
            const SizedBox(width: AppSpacing.sm),
            Text(
              formatRupiah(cost.amount),
              style: AppTextStyles.amount.copyWith(
                color: cost.amount > 0
                    ? AppColors.text
                    : AppColors.textDisabled,
              ),
            ),
            const SizedBox(width: AppSpacing.xxs),
            const Icon(
              Icons.chevron_right_rounded,
              size: AppSizes.iconSmall,
              color: AppColors.textFaint,
            ),
          ],
        ),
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
                  borderRadius: BorderRadius.circular(AppRadii.field),
                  child: Container(
                    height: AppSizes.tapTarget,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.primarySoft
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadii.field),
                      border: Border.all(
                        color: selected
                            ? AppColors.primary
                            : AppColors.borderStrong,
                        width: selected
                            ? AppSizes.focusBorder
                            : AppSizes.hairline,
                      ),
                    ),
                    child: Text(
                      '$percent%',
                      style: AppTextStyles.chip.copyWith(
                        color: selected
                            ? AppColors.primaryDark
                            : AppColors.textBody,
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

class _FixedCostResult {
  const _FixedCostResult({this.cost, this.delete = false});

  final FixedCost? cost;
  final bool delete;
}

class _FixedCostSheet extends StatefulWidget {
  const _FixedCostSheet({this.initial, required this.canDelete});

  final FixedCost? initial;
  final bool canDelete;

  @override
  State<_FixedCostSheet> createState() => _FixedCostSheetState();
}

class _FixedCostSheetState extends State<_FixedCostSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _amountController;
  bool _showNameError = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initial?.name ?? '');
    _amountController = TextEditingController(
      text: widget.initial == null || widget.initial!.amount <= 0
          ? ''
          : formatRupiahInput(widget.initial!.amount),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _showNameError = true);
      return;
    }
    final amount = parseRupiah(_amountController.text);
    Navigator.of(context).pop(
      _FixedCostResult(
        cost: FixedCost(
          name: name,
          type: widget.initial?.type ?? FixedCostTypes.lainnya,
          amount: amount,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xs,
        AppSpacing.xl,
        AppSpacing.xl + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.initial == null
                  ? 'Tambah biaya tetap'
                  : 'Ubah biaya tetap',
              style: AppTextStyles.sheetTitle,
            ),
            const SizedBox(height: AppSpacing.lg),
            LabeledTextField(
              label: 'Nama biaya',
              controller: _nameController,
              hint: 'Contoh: Kos',
              errorText: _showNameError ? 'Nama biaya wajib diisi.' : null,
              onChanged: (_) {
                if (_showNameError) setState(() => _showNameError = false);
              },
            ),
            const SizedBox(height: AppSpacing.md),
            LabeledMoneyField(
              label: 'Nominal per bulan',
              controller: _amountController,
              textInputAction: TextInputAction.done,
              onChanged: (_) {},
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(label: 'Simpan', onPressed: _submit),
            if (widget.canDelete) ...[
              const SizedBox(height: AppSpacing.xs),
              TextButton(
                onPressed: () =>
                    Navigator.of(context)
                        .pop(const _FixedCostResult(delete: true)),
                style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                child: const Text('Hapus biaya ini'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
