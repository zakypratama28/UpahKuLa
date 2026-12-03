import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../app/theme/app_sizes.dart';
import '../app/theme/app_text.dart';
import '../core/widgets/primary_button.dart';
import '../data/providers.dart';
import '../data/repositories/settings_repository.dart';
import '../features/auth/view/login_view.dart';
import '../features/auth/view/register_view.dart';
import '../features/auth/view/forgot_password_view.dart';
import '../features/auth/viewmodel/auth_viewmodel.dart';
import '../features/bills/view/bill_edit_view.dart';
import '../features/bills/view/bills_view.dart';
import '../features/calculator/view/calculator_view.dart';
import '../features/cover/view/cover_view.dart';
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

GoRouter createRouter(
  SettingsRepository settings,
  AuthController auth, {
  Listenable? refresh,
}) {
  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh == null
        ? auth
        : Listenable.merge([auth, refresh]),
    redirect: (context, state) {
      final location = state.matchedLocation;
      if (location == '/splash') return null;

      final user = auth.user;
      final onboardingDone = settings.onboardingDone;
      final setupDone = settings.setupComplete;
      final atOnboarding = location.startsWith('/onboarding');
      final atSetup = location.startsWith('/setup');
      final atCover = location == '/cover';
      final atMasuk = location == '/masuk';
      final atDaftar = location == '/daftar';
      final atLupa = location == '/lupa';
      final atIzin = location == '/izin';

      if (user == null) {
        if (atCover || atMasuk || atDaftar || atOnboarding || atLupa) {
          return null;
        }
        return '/cover';
      }

      if (!setupDone) {
        if (!onboardingDone) {
          return atOnboarding || atSetup ? null : '/onboarding/1';
        }
        return atOnboarding || atSetup ? null : '/setup/1';
      }

      if (!settings.notificationPermissionAsked) {
        return atIzin ? null : '/izin';
      }

      if (atOnboarding ||
          atSetup ||
          atCover ||
          atMasuk ||
          atDaftar ||
          atLupa ||
          atIzin) {
        return '/beranda';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashView()),
      GoRoute(path: '/cover', builder: (context, state) => const CoverView()),
      GoRoute(
        path: '/onboarding/:page',
        builder: (context, state) => OnboardingView(
          page: int.tryParse(state.pathParameters['page'] ?? '1') ?? 1,
        ),
      ),
      GoRoute(
        path: '/daftar',
        builder: (context, state) => const RegisterView(),
      ),
      GoRoute(path: '/masuk', builder: (context, state) => const LoginView()),
      GoRoute(
        path: '/lupa',
        builder: (context, state) => const ForgotPasswordView(),
      ),
      GoRoute(
        path: '/setup/:step',
        builder: (context, state) => SetupView(
          step: int.tryParse(state.pathParameters['step'] ?? '1') ?? 1,
          editMode: state.uri.queryParameters['ubah'] == '1',
        ),
      ),
      GoRoute(
        path: '/izin',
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
                path: '/beranda',
                builder: (context, state) => const HomeView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/riwayat',
                builder: (context, state) => const HistoryView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tagihan',
                builder: (context, state) => const BillsView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/akun',
                builder: (context, state) => const ProfileView(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/catat',
        builder: (context, state) => const AddExpenseView(),
      ),
      GoRoute(
        path: '/riwayat/:id/ubah',
        builder: (context, state) => EditExpenseView(
          id: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: '/riwayat/:id',
        builder: (context, state) => ExpenseDetailView(
          id: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: '/ringkasan',
        builder: (context, state) => const SummaryView(),
      ),
      GoRoute(
        path: '/panduan',
        builder: (context, state) => const RightsView(),
      ),
      GoRoute(
        path: '/tagihan/baru',
        builder: (context, state) => const BillEditView(),
      ),
      GoRoute(
        path: '/tagihan/:id',
        builder: (context, state) => BillEditView(
          billId: int.tryParse(state.pathParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/peringatan',
        builder: (context, state) => const WarningView(),
      ),
      GoRoute(
        path: '/notifikasi',
        builder: (context, state) => const NotificationsView(),
      ),
      GoRoute(
        path: '/kalkulator',
        builder: (context, state) => const CalculatorView(),
      ),
      GoRoute(
        path: '/legalitas',
        builder: (context, state) => const LegalityView(),
      ),
      GoRoute(
        path: '/pengaturan',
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
                      onPressed: () => context.go('/beranda'),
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
