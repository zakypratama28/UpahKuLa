import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/info_banner.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/step_row.dart';
import '../../../data/providers.dart';

class OnboardingView extends ConsumerStatefulWidget {
  const OnboardingView({super.key});

  @override
  ConsumerState<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends ConsumerState<OnboardingView> {
  final PageController _pageController = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(settingsRepositoryProvider).setOnboardingDone(true);
    if (!mounted) return;
    context.go('/register');
  }

  void _next() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screen),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _finish,
                  child: const Text('Lewati'),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (index) => setState(() => _page = index),
                  children: const [
                    _OnboardingPageOne(),
                    _OnboardingPageTwo(),
                    _OnboardingPageThree(),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (index) {
                  final selected = index == _page;
                  return Semantics(
                    label: 'Layar ${index + 1} dari 3',
                    selected: selected,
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
                  );
                }),
              ),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                label: _page == 2 ? 'Mulai' : 'Lanjut',
                onPressed: _page == 2 ? _finish : _next,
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
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.xxl),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              children: [
                Text('Uang aman hari ini', style: AppTextStyles.label),
                const SizedBox(height: AppSpacing.xs),
                Text('Rp74.073', style: AppTextStyles.onboardingAmount),
                const SizedBox(height: AppSpacing.xs),
                Text('Gajian 30 hari lagi', style: AppTextStyles.label),
                const SizedBox(height: AppSpacing.lg),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  child: const SizedBox(
                    height: AppSizes.progress,
                    child: ColoredBox(color: AppColors.primary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxxl),
          Text('Tahu batas belanja hari ini', style: AppTextStyles.screenTitle),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'UpahKu mengubah gajimu menjadi uang aman per hari, '
            'supaya cukup sampai gajian berikutnya.',
            style: AppTextStyles.body,
          ),
        ],
      ),
    );
  }
}

class _OnboardingPageTwo extends StatelessWidget {
  const _OnboardingPageTwo();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.xxl),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Nominal', style: AppTextStyles.label),
                const SizedBox(height: AppSpacing.xxs),
                Text('Rp18.000', style: AppTextStyles.moneyInput),
                const Divider(height: AppSpacing.xxl),
                Text('Kategori', style: AppTextStyles.label),
                const SizedBox(height: AppSpacing.xs),
                Container(
                  constraints: const BoxConstraints(minHeight: AppSizes.chip),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(AppRadii.chip),
                  ),
                  child: Text(
                    'Makan',
                    style: AppTextStyles.chip.copyWith(
                      color: AppColors.onPrimary,
                    ),
                  ),
                ),
                const Divider(height: AppSpacing.xxl),
                Row(
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.primary,
                      size: AppSizes.icon,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text('Simpan', style: AppTextStyles.amount),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxxl),
          Text('Catat dalam tiga ketukan', style: AppTextStyles.screenTitle),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Isi nominal, pilih kategori, lalu simpan. Bisa dipakai tanpa internet.',
            style: AppTextStyles.body,
          ),
          const SizedBox(height: AppSpacing.lg),
          const StepRow(number: 1, text: 'Nominal pengeluaran'),
          const StepRow(number: 2, text: 'Kategori'),
          const StepRow(number: 3, text: 'Simpan'),
        ],
      ),
    );
  }
}

class _OnboardingPageThree extends StatelessWidget {
  const _OnboardingPageThree();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.xxl),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              children: [
                Container(
                  width: AppSizes.logo,
                  height: AppSizes.logo,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(AppRadii.hero),
                  ),
                  child: const Icon(
                    Icons.verified_user_rounded,
                    size: AppSizes.iconHero,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Lewat kanal resmi OJK',
                  style: AppTextStyles.sectionTitle,
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  'Tanpa API. UpahKu hanya mengarahkanmu ke kanal resmi.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMuted,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxxl),
          Text('Cek pinjol sebelum meminjam', style: AppTextStyles.screenTitle),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Cocokkan nama perusahaan, aplikasi, dan domain lewat WhatsApp OJK, '
            'telepon 157, atau ojk.go.id.',
            style: AppTextStyles.body,
          ),
          const SizedBox(height: AppSpacing.lg),
          const InfoBanner(
            message: 'Keputusan legal atau ilegal tetap ada pada OJK.',
            icon: Icons.gavel_rounded,
          ),
        ],
      ),
    );
  }
}
