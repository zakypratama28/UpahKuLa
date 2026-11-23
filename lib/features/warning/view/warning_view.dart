import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/date/calendar.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../data/providers.dart';
import '../../../domain/calculators/runout_forecast.dart';
import '../../../domain/models/expense.dart';
import '../../home/viewmodel/home_viewmodel.dart';

class WarningView extends ConsumerWidget {
  const WarningView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(homeViewModelProvider);
    final expenses = ref.watch(allExpensesProvider).value ?? const [];
    final now = ref.watch(nowProvider)();

    return Scaffold(
      body: SafeArea(
        child: home.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) =>
              const Center(child: Text('Peringatan belum bisa dihitung.')),
          data: (state) {
            final recent = _recentSpending(expenses, now);
            final forecast = calculateRunoutForecast(
              today: dateOnly(now),
              nextPayday: state.cycle.nextPayday,
              remainingBudget: state.plan.remainingBudget,
              dailyLimit: state.plan.dailyLimit,
              recentSpending: recent,
            );
            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.xxl,
              ),
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => context.pop(),
                      tooltip: 'Kembali',
                      icon: const Icon(Icons.arrow_back_ios_new_rounded),
                    ),
                    Expanded(
                      child: Text(
                        'Peringatan dini',
                        style: AppTextStyles.screenTitle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                _WarningCard(forecast: forecast, state: state),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  '3 langkah yang bisa kamu coba',
                  style: AppTextStyles.sectionTitle,
                ),
                const SizedBox(height: AppSpacing.sm),
                _Step(
                  number: 1,
                  title: 'Kurangi belanja harian',
                  body:
                      'Turun ke ${formatRupiah(state.plan.dailyLimit)} per hari '
                      'agar uang cukup sampai gajian.',
                ),
                _Step(
                  number: 2,
                  title: 'Tunda tagihan yang tidak mendesak',
                  body: 'Tagihan tanpa denda bisa digeser setelah gajian.',
                ),
                _Step(
                  number: 3,
                  title: 'Kalau terpaksa meminjam, cek dulu',
                  body:
                      'Pastikan penyedia berizin OJK dan hitung biaya '
                      'sebenarnya.',
                ),
                const SizedBox(height: AppSpacing.md),
                OutlinedButton.icon(
                  onPressed: () => context.push('/legality'),
                  icon: const Icon(Icons.verified_user_rounded),
                  label: const Text('Cek legalitas pinjaman'),
                ),
                const SizedBox(height: AppSpacing.sm),
                PrimaryButton(
                  label: 'Mengerti',
                  onPressed: () => context.pop(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  List<int> _recentSpending(List<Expense> expenses, DateTime now) {
    final today = dateOnly(now);
    return List<int>.generate(3, (index) {
      final day = addDays(today, index - 2);
      final key = toDateKey(day);
      return expenses
          .where((expense) => toDateKey(expense.date) == key)
          .fold<int>(0, (sum, expense) => sum + expense.amount);
    });
  }
}

class _WarningCard extends StatelessWidget {
  const _WarningCard({required this.forecast, required this.state});

  final RunoutForecast forecast;
  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final runout = forecast.estimatedRunout;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.warningBg,
        borderRadius: BorderRadius.circular(AppRadii.hero),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: AppColors.warningText,
                size: AppSizes.iconLarge,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'PERKIRAAN',
                style: AppTextStyles.label.copyWith(
                  color: AppColors.warningText,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            runout == null
                ? 'Uangmu masih aman sampai gajian'
                : 'Uangmu diperkirakan habis '
                      '${formatTanggalSingkat(runout)}',
            style: AppTextStyles.screenTitle.copyWith(
              color: AppColors.warningText,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            runout == null
                ? 'Rata-rata belanjamu masih di bawah batas harian. '
                      'Pertahankan sampai gajian.'
                : 'Itu ${forecast.daysBeforePayday} hari sebelum gajian '
                      '${formatTanggalSingkat(state.cycle.nextPayday)}. '
                      'Dihitung dari rata-rata belanja 3 hari terakhir: '
                      '${formatRupiah(forecast.averageDailySpend)} per hari, '
                      'di atas batas ${formatRupiah(state.plan.dailyLimit)}.',
            style: AppTextStyles.warning,
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.title, required this.body});

  final int number;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: AppSizes.step,
            height: AppSizes.step,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(AppRadii.pill),
            ),
            child: Text(
              '$number',
              style: AppTextStyles.label.copyWith(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.cardHeading),
                const SizedBox(height: 2),
                Text(body, style: AppTextStyles.bodyMuted),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
