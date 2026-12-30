import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../providers/auth_provider.dart';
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

  // Mengirim permintaan login ke backend
  Future<void> _login() async {
    final auth = context.read<AuthProvider>();

    if (auth.isLoading) return;

    FocusScope.of(context).unfocus();

    auth.clearError();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final success = await auth.login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      TextInput.finishAutofillContext(
        shouldSave: true,
      );

      _passwordController.clear();

      // Navigasi otomatis ditambahkan pada tahap route protection
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            auth.error ?? 'Login gagal.',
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
    final auth = context.watch<AuthProvider>();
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
          autovalidateMode:
              AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const AuthHeader(
                title: 'Selamat datang!',
                description:
                    'Siap produktif lagi hari ini? '
                    'Masuk untuk mengelola penghasilanmu.',
              ),

              const SizedBox(height: 32),

              // Input email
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
                enabled: !auth.isLoading,
                validator: AuthValidators.email,
                errorText: auth.fieldError('email'),
                onChanged: (_) => auth.clearError(),
              ),

              const SizedBox(height: 20),

              // Input password
              AppTextField(
                label: 'Password',
                hint: 'Masukkan password kamu',
                controller: _passwordController,
                prefixIcon: Icons.lock_outline_rounded,
                isPassword: true,
                autocorrect: false,
                enabled: !auth.isLoading,
                textInputAction: TextInputAction.done,
                autofillHints: const [
                  AutofillHints.password,
                ],
                validator: AuthValidators.loginPassword,
                errorText: auth.fieldError('password'),
                onChanged: (_) => auth.clearError(),
                onFieldSubmitted: (_) => _login(),
              ),

              // Pesan kesalahan autentikasi
              if (auth.hasError) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        color: theme.colorScheme
                            .onErrorContainer,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          auth.error!,
                          style: TextStyle(
                            color: theme.colorScheme
                                .onErrorContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 28),

              // Tombol login
              AppButton(
                label: 'Masuk',
                icon: Icons.login_rounded,
                isLoading: auth.isLoading,
                loadingLabel: 'Sedang masuk...',
                isDisabled: auth.isAuthenticated,
                onPressed: _login,
              ),

              const SizedBox(height: 28),

              // Navigasi menuju registrasi
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment:
                    WrapCrossAlignment.center,
                children: [
                  Text(
                    'Belum punya akun?',
                    style: theme.textTheme.bodyMedium,
                  ),
                  TextButton(
                    onPressed: auth.isLoading
                        ? null
                        : () {
                            auth.clearError();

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

              Text(
                'Kelola penghasilan. Kendalikan pengeluaran.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
