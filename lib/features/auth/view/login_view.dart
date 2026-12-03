import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/widgets/primary_button.dart';
import '../viewmodel/auth_viewmodel.dart';
import 'widgets/auth_field.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ok = await context.read<AuthViewModel>().login(
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;
    if (ok) context.go('/beranda');
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthViewModel>(
      builder: (context, auth, _) => Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.xxl,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: () => context.go('/cover'),
                    tooltip: 'Kembali',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: AppSizes.iconButton,
                      minHeight: AppSizes.iconButton,
                    ),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  const AuthBrandMark(),
                  const SizedBox(height: AppSpacing.md),
                  const Text(
                    'Selamat datang kembali',
                    style: AppTextStyles.onboardingHeadline,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Masuk untuk melihat uang aman hari ini.',
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.textBody,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  LabeledTextField(
                    label: 'Email',
                    controller: _emailController,
                    hint: 'nama@email.com',
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: (value) =>
                        (value == null || value.trim().isEmpty)
                        ? 'Email wajib diisi.'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md + AppSpacing.xxs),
                  PasswordField(
                    label: 'Kata sandi',
                    controller: _passwordController,
                    textInputAction: TextInputAction.done,
                    validator: (value) => (value ?? '').isEmpty
                        ? 'Kata sandi wajib diisi.'
                        : null,
                    onChanged: (_) {
                      if (auth.error != null) auth.clearError();
                    },
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => context.go('/lupa'),
                      child: const Text('Lupa kata sandi?'),
                    ),
                  ),
                  if (auth.error != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      auth.error!,
                      style: AppTextStyles.small.copyWith(
                        color: AppColors.danger,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  PrimaryButton(
                    label: 'Masuk',
                    isLoading: auth.loading,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Center(
                    child: TextButton(
                      onPressed: () => context.go('/daftar'),
                      child: const Text.rich(
                        TextSpan(
                          text: 'Belum punya akun? ',
                          children: [
                            TextSpan(
                              text: 'Daftar',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
