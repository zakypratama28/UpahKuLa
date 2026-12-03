import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/widgets/primary_button.dart';
import '../viewmodel/auth_viewmodel.dart';
import 'widgets/auth_field.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _consent = false;
  bool _showConsentError = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  String get _strength {
    final value = _passwordController.text;
    if (value.isEmpty) return 'Minimal 8 karakter.';
    final hasLetter = RegExp('[A-Za-z]').hasMatch(value);
    final hasNumber = RegExp(r'\d').hasMatch(value);
    if (value.length < 8) return 'Kekuatan: lemah. Minimal 8 karakter.';
    if (hasLetter && hasNumber) return 'Kekuatan: kuat.';
    return 'Kekuatan: cukup. Tambahkan angka atau huruf.';
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final formValid = _formKey.currentState?.validate() ?? false;
    setState(() => _showConsentError = !_consent);
    if (!formValid || !_consent) return;
    final ok = await context.read<AuthViewModel>().register(
      name: _nameController.text,
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;
    if (ok) context.go('/setup/1');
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
                  const Text(
                    'Buat akun',
                    style: AppTextStyles.onboardingHeadline,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Akun hanya disimpan di HP ini. Tidak ada data yang dikirim '
                    'ke server.',
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.textBody,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  LabeledTextField(
                    label: 'Nama panggilan',
                    controller: _nameController,
                    hint: 'Contoh: Dimas',
                    textInputAction: TextInputAction.next,
                    validator: (value) =>
                        (value == null || value.trim().isEmpty)
                        ? 'Nama wajib diisi.'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md + AppSpacing.xxs),
                  LabeledTextField(
                    label: 'Email',
                    controller: _emailController,
                    hint: 'nama@email.com',
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      final email = value?.trim() ?? '';
                      if (email.isEmpty) return 'Email wajib diisi.';
                      final pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                      if (!pattern.hasMatch(email)) {
                        return 'Format email belum lengkap, contoh: '
                            'nama@email.com';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md + AppSpacing.xxs),
                  PasswordField(
                    label: 'Kata sandi',
                    controller: _passwordController,
                    textInputAction: TextInputAction.next,
                    helperText: _strength,
                    validator: (value) {
                      if ((value ?? '').length < 8) {
                        return 'Kata sandi minimal 8 karakter.';
                      }
                      return null;
                    },
                    onChanged: (_) {
                      setState(() {});
                      if (auth.error != null) auth.clearError();
                    },
                  ),
                  const SizedBox(height: AppSpacing.md + AppSpacing.xxs),
                  PasswordField(
                    label: 'Ulangi kata sandi',
                    controller: _confirmController,
                    textInputAction: TextInputAction.done,
                    validator: (value) => value != _passwordController.text
                        ? 'Ulangi kata sandi dengan benar.'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Checkbox(
                        value: _consent,
                        onChanged: (value) => setState(() {
                          _consent = value ?? false;
                          _showConsentError = false;
                        }),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.sm),
                          child: Text(
                            'Saya paham catatan keuangan saya hanya tersimpan '
                            'di perangkat ini.',
                            style: AppTextStyles.small,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_showConsentError)
                    Text(
                      'Centang persetujuan untuk melanjutkan.',
                      style: AppTextStyles.small.copyWith(
                        color: AppColors.danger,
                      ),
                    ),
                  if (auth.error != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      auth.error!,
                      style: AppTextStyles.small.copyWith(
                        color: AppColors.danger,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  PrimaryButton(
                    label: 'Daftar',
                    isLoading: auth.loading,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Center(
                    child: TextButton(
                      onPressed: () => context.go('/masuk'),
                      child: const Text('Sudah punya akun? Masuk'),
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
