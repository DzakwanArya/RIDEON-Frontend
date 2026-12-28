import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/env_config.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../utils/auth_validators.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_layout.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Membatasi demo login pada development mode.
  bool get _enableDemoLogin =>
      kDebugMode && EnvConfig.isDevelopment;

  // Memvalidasi form dan menjalankan login sementara.
  void _login() {
    FocusScope.of(context).unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    TextInput.finishAutofillContext(shouldSave: false);

    // Masuk ke Dashboard tanpa backend saat development.
    if (_enableDemoLogin) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();

      context.goNamed(AppRoutes.dashboardName);
      return;
    }

    // Autentikasi production menunggu integrasi API.
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Layanan autentikasi belum terhubung.',
          ),
        ),
      );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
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
      child: AutofillGroup(
        onDisposeAction: AutofillContextAction.cancel,
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const AuthHeader(
                title: 'Selamat datang!',
                description:
                    'Siap produktif lagi hari ini? '
                    'Masuk untuk mengelola penghasilanmu.',
              ),
              const SizedBox(height: 32),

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
              const SizedBox(height: 20),

              // Input password.
              AppTextField(
                label: 'Password',
                hint: 'Masukkan password kamu',
                controller: _passwordController,
                prefixIcon: Icons.lock_outline_rounded,
                isPassword: true,
                autocorrect: false,
                textInputAction: TextInputAction.done,
                autofillHints: const [
                  AutofillHints.password,
                ],
                validator: AuthValidators.loginPassword,
                onFieldSubmitted: (_) => _login(),
              ),
              const SizedBox(height: 28),

              // Tombol masuk.
              AppButton(
                label: 'Masuk',
                icon: Icons.login_rounded,
                onPressed: _login,
              ),
              const SizedBox(height: 28),

              // Navigasi menuju pendaftaran.
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Belum punya akun?',
                    style: theme.textTheme.bodyMedium,
                  ),
                  TextButton(
                    onPressed: () {
                      context.pushNamed(
                        AppRoutes.registerName,
                      );
                    },
                    child: Text(
                      'Daftar',
                      style: TextStyle(
                        color: accentColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Informasi branding.
              Text(
                'Kelola penghasilan. Kendalikan pengeluaran.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),

              // Informasi login sementara.
              if (_enableDemoLogin) ...[
                const SizedBox(height: 16),
                Text(
                  'Development Mode • Demo Login',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: accentColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}