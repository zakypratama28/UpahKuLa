import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/date/calendar.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/widgets/app_layout.dart';
import '../../../core/widgets/labeled_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../domain/models/bill.dart';
import '../viewmodel/bill_viewmodel.dart';

class BillEditView extends StatefulWidget {
  const BillEditView({super.key, this.billId});

  final int? billId;

  @override
  State<BillEditView> createState() => _BillEditViewState();
}

class _BillEditViewState extends State<BillEditView> {
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  late DateTime _dueDate;
  bool _monthly = true;
  int _reminderDays = 3;
  Bill? _existing;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final viewModel = context.read<BillViewModel>();
    _dueDate = viewModel.today;
    final id = widget.billId;
    if (id == null) return;
    viewModel.getById(id).then((bill) {
      if (!mounted || bill == null) return;
      setState(() {
        _existing = bill;
        _nameController.text = bill.name;
        _amountController.text = formatRupiahInput(bill.amount);
        _dueDate = bill.dueDate;
        _monthly = bill.monthlyRecurring;
        _reminderDays = bill.reminderDays;
      });
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _dueDate = dateOnly(picked));
  }

  Future<void> _save(Bill? existing) async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final name = _nameController.text.trim();
    final amount = parseRupiah(_amountController.text);
    if (name.isEmpty || amount <= 0) return;
    setState(() => _saving = true);
    final bill = Bill(
      id: existing?.id,
      name: name,
      amount: amount,
      dueDate: _dueDate,
      monthlyRecurring: _monthly,
      paid: existing?.paid ?? false,
      paidDate: existing?.paidDate,
      reminderDays: _reminderDays,
    );
    final viewModel = context.read<BillViewModel>();
    final saved = existing == null
        ? await viewModel.add(bill)
        : await viewModel.update(bill);
    if (!mounted) return;
    if (!saved) {
      setState(() => _saving = false);
      return;
    }
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final existing = _existing;

    return Scaffold(
      body: Form(
        key: _formKey,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.xxl,
            ),
            children: [
              AppPageHeader(
                title: existing == null ? 'Tambah tagihan' : 'Ubah tagihan',
                onBack: () => context.pop(),
              ),
              const SizedBox(height: AppSpacing.md),
              LabeledTextField(
                label: 'Nama tagihan',
                controller: _nameController,
                hint: 'Paket internet',
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Nama tagihan wajib diisi.'
                    : null,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSpacing.md),
              LabeledMoneyField(
                label: 'Nominal',
                controller: _amountController,
                validator: (value) => parseRupiah(value ?? '') <= 0
                    ? 'Nominal harus lebih dari 0.'
                    : null,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSpacing.md),
              const AppFieldLabel('Tanggal jatuh tempo'),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(AppRadii.field),
                child: Container(
                  height: AppSizes.input,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadii.field),
                    border: Border.all(color: AppColors.borderStrong),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          formatTanggalSingkat(_dueDate),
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
              const SizedBox(height: AppSpacing.md),
              const AppFieldLabel('Pengulangan'),
              AppSegmentedTabs(
                labels: const ['Tiap bulan', 'Sekali saja'],
                selectedIndex: _monthly ? 0 : 1,
                onSelected: (index) => setState(() => _monthly = index == 0),
              ),
              const SizedBox(height: AppSpacing.md),
              const AppFieldLabel('Pengingat'),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 3, label: Text('H-3')),
                  ButtonSegment(value: 1, label: Text('H-1')),
                  ButtonSegment(value: 0, label: Text('Hari H')),
                ],
                selected: {_reminderDays},
                showSelectedIcon: false,
                onSelectionChanged: (values) =>
                    setState(() => _reminderDays = values.first),
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: existing == null ? 'Simpan tagihan' : 'Simpan perubahan',
                isLoading: _saving,
                onPressed: _saving ? null : () => _save(existing),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Menandai lunas otomatis mencatat pengeluaran.',
                textAlign: TextAlign.center,
                style: AppTextStyles.small,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
