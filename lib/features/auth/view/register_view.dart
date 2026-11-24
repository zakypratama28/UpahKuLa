import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/widgets/primary_button.dart';
import '../viewmodel/auth_viewmodel.dart';
import 'widgets/auth_field.dart';

class RegisterView extends ConsumerStatefulWidget {
  const RegisterView({super.key});

  @override
  ConsumerState<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends ConsumerState<RegisterView> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _consent = false;
  String? _passwordError;
  String? _confirmError;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _passwordError = _passwordController.text.length < 6
          ? 'Kata sandi minimal 6 karakter.'
          : null;
      _confirmError = _confirmController.text != _passwordController.text
          ? 'Ulangi kata sandi dengan benar.'
          : null;
    });
    if (_nameController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty ||
        _passwordError != null ||
        _confirmError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Isi nama, email, dan kata sandi minimal 6 karakter.'),
        ),
      );
      return;
    }
    if (!_consent) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Centang persetujuan untuk melanjutkan.')),
      );
      return;
    }
    final ok = await ref
        .read(authControllerProvider)
        .register(
          name: _nameController.text,
          email: _emailController.text,
          password: _passwordController.text,
        );
    if (!mounted) return;
    if (ok) context.go('/setup');
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.md,
            AppSpacing.xl,
            AppSpacing.xxl,
          ),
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
              const Text('Buat akun', style: AppTextStyles.onboardingHeadline),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Akun hanya disimpan di HP ini. Tidak ada data yang dikirim '
                'ke server.',
                style: AppTextStyles.body.copyWith(color: AppColors.textBody),
              ),
              const SizedBox(height: AppSpacing.xl),
              LabeledTextField(
                label: 'Nama panggilan',
                controller: _nameController,
                hint: 'Contoh: Dimas',
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.md + AppSpacing.xxs),
              LabeledTextField(
                label: 'Email',
                controller: _emailController,
                hint: 'nama@email.com',
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.md + AppSpacing.xxs),
              PasswordField(
                label: 'Kata sandi',
                controller: _passwordController,
                textInputAction: TextInputAction.next,
                errorText: _passwordError,
                helperText:
                    'Gunakan huruf dan angka. Kata sandi disimpan sebagai hash '
                    'di perangkat.',
                onChanged: (_) {
                  if (_passwordError != null) {
                    setState(() => _passwordError = null);
                  }
                  if (auth.error != null) auth.clearError();
                },
              ),
              const SizedBox(height: AppSpacing.md + AppSpacing.xxs),
              PasswordField(
                label: 'Ulangi kata sandi',
                controller: _confirmController,
                textInputAction: TextInputAction.done,
                errorText: _confirmError,
                onChanged: (_) {
                  if (_confirmError != null) {
                    setState(() => _confirmError = null);
                  }
                },
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
                    value: _consent,
                    onChanged: (value) =>
                        setState(() => _consent = value ?? false),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.sm),
                      child: Text(
                        'Saya setuju dengan kebijakan privasi. Data hanya '
                        'diproses di perangkat sesuai UU PDP No. 27 Tahun 2022.',
                        style: AppTextStyles.small,
                      ),
                    ),
                  ),
                ],
              ),
              if (auth.error != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  auth.error!,
                  style: AppTextStyles.small.copyWith(color: AppColors.danger),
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
                  onPressed: () => context.go('/login'),
                  child: const Text('Sudah punya akun? Masuk'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
