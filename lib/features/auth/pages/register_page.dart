import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../utils/auth_validators.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_layout.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Memvalidasi data pendaftaran sebelum integrasi API.
  void _register() {
    FocusScope.of(context).unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    TextInput.finishAutofillContext(shouldSave: false);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Form valid. Layanan pendaftaran belum terhubung.',
          ),
        ),
      );
  }

  // Kembali menuju halaman login.
  void _openLogin() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.goNamed(AppRoutes.loginName);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final accentColor = isDark
        ? AppColors.primaryLight
        : AppColors.primaryDark;

    return AuthLayout(
      showBackButton: true,
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          autovalidateMode:
              AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const AuthHeader(
                title: 'Mulai perjalananmu.',
                description:
                    'Buat akun RIDEON dan mulai kelola '
                    'keuanganmu dengan lebih cerdas.',
              ),
              const SizedBox(height: 28),

              // Input nama lengkap.
              AppTextField(
                label: 'Nama lengkap',
                hint: 'Masukkan nama lengkap',
                controller: _nameController,
                prefixIcon: Icons.person_outline_rounded,
                keyboardType: TextInputType.name,
                textInputAction: TextInputAction.next,
                autofillHints: const [
                  AutofillHints.name,
                ],
                validator: AuthValidators.name,
              ),
              const SizedBox(height: 18),

              // Input email.
              AppTextField(
                label: 'Email',
                hint: 'Masukkan email kamu',
                controller: _emailController,
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [
                  AutofillHints.email,
                ],
                validator: AuthValidators.email,
              ),
              const SizedBox(height: 18),

              // Input password baru.
              AppTextField(
                label: 'Password',
                hint: 'Minimal 8 karakter',
                controller: _passwordController,
                prefixIcon: Icons.lock_outline_rounded,
                isPassword: true,
                autocorrect: false,
                textInputAction: TextInputAction.next,
                autofillHints: const [
                  AutofillHints.newPassword,
                ],
                validator: AuthValidators.password,
              ),
              const SizedBox(height: 18),

              // Konfirmasi password.
              AppTextField(
                label: 'Konfirmasi password',
                hint: 'Ulangi password kamu',
                controller: _confirmPasswordController,
                prefixIcon: Icons.verified_user_outlined,
                isPassword: true,
                autocorrect: false,
                textInputAction: TextInputAction.done,
                validator: (value) {
                  return AuthValidators.confirmPassword(
                    value,
                    _passwordController.text,
                  );
                },
                onFieldSubmitted: (_) => _register(),
              ),
              const SizedBox(height: 28),

              // Tombol pendaftaran.
              AppButton(
                label: 'Daftar Sekarang',
                icon: Icons.person_add_alt_1_rounded,
                onPressed: _register,
              ),
              const SizedBox(height: 20),

              // Navigasi menuju login.
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Sudah punya akun?',
                    style: theme.textTheme.bodyMedium,
                  ),
                  TextButton(
                    onPressed: _openLogin,
                    child: Text(
                      'Masuk',
                      style: TextStyle(
                        color: accentColor,
                        fontWeight: FontWeight.w800,
                      ),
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