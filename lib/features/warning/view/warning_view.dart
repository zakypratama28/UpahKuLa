import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/format/rupiah.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/widgets/app_layout.dart';
import '../../../domain/calculators/seven_day_spending.dart';
import '../../home/viewmodel/home_viewmodel.dart';

class WarningView extends StatelessWidget {
  const WarningView({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeViewModel>(
      builder: (context, home, _) {
        if (home.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final state = home.state;
        if (state == null) {
          return const Scaffold(
            body: Center(child: Text('Peringatan belum bisa dihitung.')),
          );
        }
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
                  title: 'Peringatan dini',
                  onBack: () => context.pop(),
                ),
                const SizedBox(height: AppSpacing.sm),
                _WarningCard(state: state),
                const SizedBox(height: AppSpacing.sm),
                _SpendingChart(
                  days: state.sevenDaySpending,
                  dailyLimit: state.plan.dailyLimit,
                ),
                const SizedBox(height: AppSpacing.md),
                const Text(
                  'Tiga langkah yang disarankan',
                  style: AppTextStyles.sectionTitle,
                ),
                const SizedBox(height: AppSpacing.xs),
                _Step(
                  number: 1,
                  title: 'Kurangi belanja harian',
                  body:
                      'Tahan di ${formatRupiah(state.plan.dailyLimit)} per hari '
                      'agar uang cukup sampai gajian.',
                ),
                _Step(
                  number: 2,
                  title: 'Tunda tagihan yang tidak mendesak',
                  body: 'Utamakan kos dan cicilan yang jatuh tempo lebih dulu.',
                ),
                _Step(
                  number: 3,
                  title: 'Cek opsi pinjaman yang legal',
                  body:
                      'Kalau terpaksa meminjam, cek legalitasnya dulu. Jangan '
                      'pakai pinjaman untuk menutup pinjaman lain.',
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: AppSizes.button,
                        child: OutlinedButton(
                          onPressed: () => context.go('/riwayat'),
                          child: const Text('Lihat riwayat'),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: SizedBox(
                        height: AppSizes.button,
                        child: FilledButton(
                          onPressed: () => context.push('/legalitas'),
                          child: const Text('Cek Legalitas'),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _WarningCard extends StatelessWidget {
  const _WarningCard({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final forecast = state.forecast;
    final runout = forecast.estimatedRunout;
    final title = runout == null
        ? 'Uangmu masih aman sampai gajian'
        : 'Uang diperkirakan habis ${formatTanggalBulan(runout)}';
    final before = forecast.daysBeforePayday;
    final body = runout == null
        ? 'Rata-rata belanjamu masih di bawah batas harian. Pertahankan '
              'sampai gajian berikutnya.'
        : '${before <= 0
                  ? 'Pada hari gajian'
                  : before == 1
                  ? 'Satu hari'
                  : '$before hari'} '
              'sebelum gajian ${formatTanggalBulan(state.cycle.nextPayday)}. '
              'Rata-rata belanjamu ${formatRupiah(forecast.averageDailySpend)} '
              'per hari, batas amannya '
              '${formatRupiah(state.plan.dailyLimit)}.';
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.warningBg,
        borderRadius: BorderRadius.circular(AppRadii.hero),
        border: Border.all(color: AppColors.warningBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: AppColors.warningText,
                size: AppSizes.icon,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'Perlu perhatian',
                  style: AppTextStyles.smallStrong.copyWith(
                    color: AppColors.warningText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(title, style: AppTextStyles.warningTitle),
          const SizedBox(height: AppSpacing.xs),
          Text(body, style: AppTextStyles.warning),
        ],
      ),
    );
  }
}

class _SpendingChart extends StatelessWidget {
  const _SpendingChart({required this.days, required this.dailyLimit});

  final List<DailySpending> days;
  final int dailyLimit;

  @override
  Widget build(BuildContext context) {
    final maxAmount = days.fold<int>(
      dailyLimit,
      (max, day) => math.max(max, day.amount),
    );
    final safeMax = maxAmount <= 0 ? 1 : maxAmount;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.sm + AppSpacing.xxs,
        AppSpacing.sm + AppSpacing.xxs,
        AppSpacing.sm + AppSpacing.xxs,
        AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                flex: 3,
                child: Text(
                  'Belanja 7 hari terakhir',
                  style: AppTextStyles.cardHeading,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                flex: 2,
                child: Text(
                  'dalam ribu rupiah',
                  textAlign: TextAlign.right,
                  style: AppTextStyles.small,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: AppSizes.chart,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final chartHeight = constraints.maxHeight - 26;
                final lineY = dailyLimit <= 0
                    ? 0.0
                    : (dailyLimit / safeMax * chartHeight).clamp(
                        0.0,
                        chartHeight,
                      );
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: lineY,
                      child: const _DashedLine(),
                    ),
                    if (dailyLimit > 0)
                      Positioned(
                        right: 0,
                        bottom: lineY + 2,
                        child: Container(
                          color: AppColors.surface,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xxs,
                          ),
                          child: Text(
                            'batas ${dailyLimit ~/ 1000}',
                            style: AppTextStyles.nav.copyWith(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    Align(
                      alignment: Alignment.bottomLeft,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: days
                            .map(
                              (day) => Expanded(
                                child: Semantics(
                                  label:
                                      '${formatTanggalBulan(day.date)}, '
                                      '${formatRupiah(day.amount)}',
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 2,
                                    ),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Container(
                                          height: day.amount <= 0
                                              ? AppSpacing.xxs
                                              : (day.amount /
                                                        safeMax *
                                                        chartHeight)
                                                    .clamp(
                                                      AppSpacing.xxs,
                                                      chartHeight,
                                                    ),
                                          decoration: BoxDecoration(
                                            color: day.amount > dailyLimit
                                                ? AppColors.chartOver
                                                : AppColors.primary,
                                            borderRadius:
                                                const BorderRadius.vertical(
                                                  top: Radius.circular(
                                                    AppSpacing.xxs,
                                                  ),
                                                ),
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.xxs),
                                        Text(
                                          '${day.date.day}',
                                          style: AppTextStyles.nav,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            )
                            .toList(growable: false),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedLine extends StatelessWidget {
  const _DashedLine();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.stroke,
      width: double.infinity,
      child: CustomPaint(painter: _DashedLinePainter()),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    const dash = 6.0;
    const gap = 4.0;
    var x = 0.0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + dash, 0), paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.title, required this.body});

  final int number;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: AppSizes.step,
            height: AppSizes.step,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$number',
              style: AppTextStyles.smallStrong.copyWith(
                color: AppColors.primaryDark,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.cardHeading),
                const SizedBox(height: AppSizes.stroke),
                Text(body, style: AppTextStyles.bodyMuted),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
