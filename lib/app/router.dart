import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../app/theme/app_sizes.dart';
import '../app/theme/app_text.dart';
import '../core/widgets/primary_button.dart';
import '../data/providers.dart';
import '../data/repositories/settings_repository.dart';
import '../features/cover/view/cover_view.dart';
import '../features/bills/view/bill_edit_view.dart';
import '../features/bills/view/bills_view.dart';
import '../features/auth/view/login_view.dart';
import '../features/auth/view/forgot_password_view.dart';
import '../features/auth/view/register_view.dart';
import '../features/auth/viewmodel/auth_viewmodel.dart';
import '../features/calculator/view/calculator_view.dart';
import '../features/expense/view/add_expense_view.dart';
import '../features/history/view/edit_expense_view.dart';
import '../features/history/view/expense_detail_view.dart';
import '../features/history/view/history_view.dart';
import '../features/home/view/home_view.dart';
import '../features/legality/view/legality_view.dart';
import '../features/notifications/view/notification_permission_view.dart';
import '../features/notifications/view/notifications_view.dart';
import '../features/onboarding/view/onboarding_view.dart';
import '../features/profile/view/profile_view.dart';
import '../features/rights/view/rights_view.dart';
import '../features/settings/view/settings_view.dart';
import '../features/setup/view/setup_view.dart';
import '../features/splash/view/splash_view.dart';
import '../features/summary/view/summary_view.dart';
import '../features/warning/view/warning_view.dart';
import 'app_shell.dart';

GoRouter createRouter(SettingsRepository settings, AuthController auth) {
  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: auth,
    redirect: (context, state) {
      final location = state.matchedLocation;
      if (location == '/splash') return null;

      final user = auth.user;
      final onboardingDone = settings.onboardingDone;
      final setupDone = settings.setupComplete;
      final atOnboarding = location == '/onboarding';
      final atSetup = location == '/setup';
      final atCover = location == '/cover';
      final atLogin = location == '/login';
      final atRegister = location == '/register';
      final atForgot = location == '/forgot-password';
      final atPermission = location == '/notification-permission';

      if (user == null) {
        if (atCover || atLogin || atRegister || atOnboarding || atForgot) {
          return null;
        }
        return '/cover';
      }

      if (!setupDone) {
        if (!onboardingDone) {
          return atOnboarding || atSetup ? null : '/onboarding';
        }
        return atOnboarding || atSetup ? null : '/setup';
      }

      if (!settings.notificationPermissionAsked) {
        return atPermission ? null : '/notification-permission';
      }

      if (atOnboarding ||
          atSetup ||
          atCover ||
          atLogin ||
          atRegister ||
          atForgot ||
          atPermission) {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashView()),
      GoRoute(path: '/cover', builder: (context, state) => const CoverView()),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingView(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterView(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginView()),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordView(),
      ),
      GoRoute(path: '/setup', builder: (context, state) => const SetupView()),
      GoRoute(
        path: '/setup/edit',
        builder: (context, state) => const SetupView(editMode: true),
      ),
      GoRoute(
        path: '/notification-permission',
        builder: (context, state) => const NotificationPermissionView(),
      ),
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
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileView(),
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
        path: '/history/edit/:id',
        builder: (context, state) => EditExpenseView(
          id: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: '/history/detail/:id',
        builder: (context, state) => ExpenseDetailView(
          id: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: '/summary',
        builder: (context, state) => const SummaryView(),
      ),
      GoRoute(path: '/rights', builder: (context, state) => const RightsView()),
      GoRoute(
        path: '/bills/edit',
        builder: (context, state) => const BillEditView(),
      ),
      GoRoute(
        path: '/bills/edit/:id',
        builder: (context, state) => BillEditView(
          billId: int.tryParse(state.pathParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/warning',
        builder: (context, state) => const WarningView(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsView(),
      ),
      GoRoute(
        path: '/calculator',
        builder: (context, state) => const CalculatorView(),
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
  final router = createRouter(
    ref.watch(settingsRepositoryProvider),
    ref.watch(authControllerProvider),
  );
  ref.onDispose(router.dispose);
  return router;
});
