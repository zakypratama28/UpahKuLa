import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/info_banner.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../data/providers.dart';
import 'privacy_view.dart';

class OnboardingView extends ConsumerStatefulWidget {
  const OnboardingView({super.key, this.page = 1});

  final int page;

  @override
  ConsumerState<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends ConsumerState<OnboardingView> {
  int get _page => widget.page.clamp(1, 3);

  Future<void> _finish() async {
    await ref.read(settingsRepositoryProvider).setOnboardingDone(true);
    if (!mounted) return;
    context.go('/daftar');
  }

  void _next() => context.go('/onboarding/${_page + 1}');

  void _back() => context.go('/onboarding/${_page - 1}');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.md,
            AppSpacing.xl,
            AppSpacing.xxl,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '$_page dari 3',
                      style: AppTextStyles.smallStrong,
                    ),
                  ),
                  TextButton(onPressed: _finish, child: const Text('Lewati')),
                ],
              ),
              Expanded(
                child: switch (_page) {
                  1 => const _OnboardingPageOne(),
                  2 => const _OnboardingPageTwo(),
                  _ => const _OnboardingPageThree(),
                },
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (index) {
                  final selected = index + 1 == _page;
                  return Semantics(
                    label: 'Layar ${index + 1} dari 3',
                    selected: selected,
                    child: InkWell(
                      onTap: () => context.go('/onboarding/${index + 1}'),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        margin: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xxs,
                        ),
                        width: selected ? AppSizes.dotActive : AppSizes.dot,
                        height: AppSizes.dot,
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.primary
                              : AppColors.borderStrong,
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: AppSpacing.xl),
              Row(
                children: [
                  if (_page > 1) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _back,
                        child: const Text('Kembali'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  Expanded(
                    flex: 2,
                    child: PrimaryButton(
                      label: _page == 3 ? 'Buat akun' : 'Lanjut',
                      onPressed: _page == 3 ? _finish : _next,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingPageOne extends StatelessWidget {
  const _OnboardingPageOne();

  @override
  Widget build(BuildContext context) {
    return const _OnboardingPageLayout(
      illustration: _BudgetRing(),
      title: 'Aman hari ini',
      body:
          'Isi gaji dan tanggal gajian. UpahKu membagi uangmu menjadi batas '
          'aman per hari sampai gajian berikutnya.',
    );
  }
}

class _OnboardingPageTwo extends StatelessWidget {
  const _OnboardingPageTwo();

  @override
  Widget build(BuildContext context) {
    return _OnboardingPageLayout(
      illustration: AppCard(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _StepLine(number: 1, label: 'Nominal pengeluaran'),
            const SizedBox(height: AppSpacing.sm),
            const _StepLine(number: 2, label: 'Pilih kategori'),
            const SizedBox(height: AppSpacing.sm),
            const _StepLine(number: 3, label: 'Simpan catatan'),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: Text('Rp18.000', style: AppTextStyles.previewAmount),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xxs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Text(
                    'Makan',
                    style: AppTextStyles.labelOnSoft.copyWith(
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      title: 'Diberi tahu sebelum uang habis',
      body:
          'Jika belanjamu melewati batas, UpahKu memperkirakan tanggal uang '
          'habis dan menyarankan tiga langkah.',
    );
  }
}

class _OnboardingPageThree extends StatelessWidget {
  const _OnboardingPageThree();

  @override
  Widget build(BuildContext context) {
    return _OnboardingPageLayout(
      illustration: Container(
        width: AppSizes.onboardingMark,
        height: AppSizes.onboardingMark,
        decoration: BoxDecoration(
          color: AppColors.primarySoft,
          borderRadius: BorderRadius.circular(AppRadii.hero),
        ),
        child: const Icon(
          Icons.verified_user_rounded,
          size: 84,
          color: AppColors.primary,
        ),
      ),
      title: 'Cek sebelum meminjam',
      body:
          'Hitung biaya pinjaman sebenarnya dan buka kanal resmi OJK dalam '
          'satu menit. Status legal ditentukan OJK, bukan aplikasi.',
      footer: Column(
        children: [
          const InfoBanner(
            message: 'Keputusan legal atau ilegal tetap ada pada OJK.',
            icon: Icons.gavel_rounded,
          ),
          TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const PrivacyView()),
            ),
            child: const Text('Baca kebijakan data'),
          ),
        ],
      ),
    );
  }
}

class _OnboardingPageLayout extends StatelessWidget {
  const _OnboardingPageLayout({
    required this.illustration,
    required this.title,
    required this.body,
    this.footer,
  });

  final Widget illustration;
  final String title;
  final String body;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: Column(
          children: [
            SizedBox(
              height: AppSizes.onboardingPageArt,
              child: Center(child: illustration),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTextStyles.onboardingHeadline,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(body, textAlign: TextAlign.center, style: AppTextStyles.body),
            if (footer != null) ...[
              const SizedBox(height: AppSpacing.lg),
              footer!,
            ],
          ],
        ),
      ),
    );
  }
}

class _BudgetRing extends StatelessWidget {
  const _BudgetRing();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.budgetRing,
      height: AppSizes.budgetRing,
      decoration: const BoxDecoration(
        color: AppColors.primarySoft,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Container(
        width: AppSizes.budgetRingInner,
        height: AppSizes.budgetRingInner,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.primary,
            width: AppSizes.ringBorder,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Aman hari ini', style: AppTextStyles.smallStrong),
                const SizedBox(height: AppSpacing.xxs),
                const Text('Rp74.073', style: AppTextStyles.ringAmount),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  '9 hari lagi gajian',
                  style: AppTextStyles.smallStrong.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepLine extends StatelessWidget {
  const _StepLine({required this.number, required this.label});

  final int number;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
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
        Expanded(child: Text(label, style: AppTextStyles.bodyStrong)),
      ],
    );
  }
}
