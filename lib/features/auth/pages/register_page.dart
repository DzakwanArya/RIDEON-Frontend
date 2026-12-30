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
  final _confirmPasswordController =
      TextEditingController();

  // Mengirim data registrasi ke backend
  Future<void> _register() async {
    final auth = context.read<AuthProvider>();

    if (auth.isLoading) return;

    FocusScope.of(context).unfocus();

    auth.clearError();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final success = await auth.register(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      passwordConfirmation:
          _confirmPasswordController.text,
    );

    if (!mounted) return;

    if (success) {
      TextInput.finishAutofillContext(
        shouldSave: true,
      );

      _passwordController.clear();
      _confirmPasswordController.clear();

      // Navigasi otomatis ditambahkan pada tahap route protection
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            auth.error ?? 'Pendaftaran gagal.',
          ),
        ),
      );
  }

  // Kembali menuju halaman login
  void _openLogin() {
    context.read<AuthProvider>().clearError();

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
    final auth = context.watch<AuthProvider>();
    final theme = Theme.of(context);

    final isDark = theme.brightness == Brightness.dark;

    final accentColor = isDark
        ? AppColors.primaryLight
        : AppColors.primaryDark;

    return PopScope(
      canPop: !auth.isLoading,
      child: AuthLayout(
        showBackButton: true,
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
                  title: 'Mulai perjalananmu.',
                  description:
                      'Buat akun RIDEON dan mulai kelola '
                      'keuanganmu dengan lebih cerdas.',
                ),

                const SizedBox(height: 28),

                // Input nama lengkap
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
                  enabled: !auth.isLoading,
                  validator: AuthValidators.name,
                  errorText: auth.fieldError('name'),
                  onChanged: (_) => auth.clearError(),
                ),

                const SizedBox(height: 18),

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

                const SizedBox(height: 18),

                // Input password
                AppTextField(
                  label: 'Password',
                  hint: 'Minimal 8 karakter',
                  controller: _passwordController,
                  prefixIcon: Icons.lock_outline_rounded,
                  isPassword: true,
                  autocorrect: false,
                  enabled: !auth.isLoading,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [
                    AutofillHints.newPassword,
                  ],
                  validator: AuthValidators.password,
                  errorText: auth.fieldError('password'),
                  onChanged: (_) => auth.clearError(),
                ),

                const SizedBox(height: 18),

                // Konfirmasi password
                AppTextField(
                  label: 'Konfirmasi password',
                  hint: 'Ulangi password kamu',
                  controller: _confirmPasswordController,
                  prefixIcon: Icons.verified_user_outlined,
                  isPassword: true,
                  autocorrect: false,
                  enabled: !auth.isLoading,
                  textInputAction: TextInputAction.done,
                  validator: (value) {
                    return AuthValidators.confirmPassword(
                      value,
                      _passwordController.text,
                    );
                  },
                  errorText: auth.fieldError(
                    'password_confirmation',
                  ),
                  onChanged: (_) => auth.clearError(),
                  onFieldSubmitted: (_) => _register(),
                ),

                // Pesan kesalahan registrasi
                if (auth.hasError) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color:
                          theme.colorScheme.errorContainer,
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

                // Tombol registrasi
                AppButton(
                  label: 'Daftar Sekarang',
                  icon: Icons.person_add_alt_1_rounded,
                  isLoading: auth.isLoading,
                  loadingLabel: 'Membuat akun...',
                  isDisabled: auth.isAuthenticated,
                  onPressed: _register,
                ),

                const SizedBox(height: 20),

                // Navigasi menuju login
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment:
                      WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Sudah punya akun?',
                      style: theme.textTheme.bodyMedium,
                    ),
                    TextButton(
                      onPressed: auth.isLoading
                          ? null
                          : _openLogin,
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
      ),
    );
  }
}
