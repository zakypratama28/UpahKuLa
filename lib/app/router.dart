import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../app/theme/app_sizes.dart';
import '../app/theme/app_text.dart';
import '../core/widgets/primary_button.dart';
import '../data/providers.dart';
import '../data/repositories/settings_repository.dart';
import '../features/bills/view/bills_view.dart';
import '../features/expense/view/add_expense_view.dart';
import '../features/history/view/history_view.dart';
import '../features/home/view/home_view.dart';
import '../features/legality/view/legality_view.dart';
import '../features/onboarding/view/onboarding_view.dart';
import '../features/settings/view/settings_view.dart';
import '../features/setup/view/setup_view.dart';
import '../features/splash/view/splash_view.dart';
import 'app_shell.dart';

GoRouter createRouter(SettingsRepository settings) {
  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final location = state.matchedLocation;
      if (location == '/splash') return null;

      final onboardingDone = settings.onboardingDone;
      final setupDone = settings.setupComplete;
      final atOnboarding = location == '/onboarding';
      final atSetup = location == '/setup';

      if (!setupDone) {
        if (!onboardingDone) {
          return atOnboarding || atSetup ? null : '/onboarding';
        }
        return atOnboarding || atSetup ? null : '/setup';
      }

      if (atOnboarding || atSetup) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashView()),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingView(),
      ),
      GoRoute(path: '/setup', builder: (context, state) => const SetupView()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/history',
                builder: (context, state) => const HistoryView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/bills',
                builder: (context, state) => const BillsView(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/home/add',
        builder: (context, state) => const AddExpenseView(),
      ),
      GoRoute(
        path: '/legality',
        builder: (context, state) => const LegalityView(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsView(),
      ),
    ],
    errorBuilder: (context, state) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.screen),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppSizes.maxText),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Halaman tidak ditemukan.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.screenTitle,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    PrimaryButton(
                      label: 'Ke Beranda',
                      onPressed: () => context.go('/home'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

final routerProvider = Provider<GoRouter>((ref) {
  final router = createRouter(ref.watch(settingsRepositoryProvider));
  ref.onDispose(router.dispose);
  return router;
});
