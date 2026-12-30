import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/network/api_client.dart';

import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_text_field.dart';

import '../../auth/providers/auth_provider.dart';
import '../repositories/profile_api_repository.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();

  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmationController = TextEditingController();

  bool _isSaving = false;

  // Memvalidasi password saat ini.
  String? _validateCurrentPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password saat ini wajib diisi.';
    }

    if (utf8.encode(value).length > 72) {
      return 'Password maksimal 72 byte.';
    }

    return null;
  }

  // Memvalidasi password baru.
  String? _validateNewPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password baru wajib diisi.';
    }

    if (value.runes.length < 8) {
      return 'Password minimal 8 karakter.';
    }

    if (utf8.encode(value).length > 72) {
      return 'Password maksimal 72 byte.';
    }

    if (value == _currentPasswordController.text) {
      return 'Gunakan password yang berbeda.';
    }

    return null;
  }

  // Memvalidasi konfirmasi password.
  String? _validateConfirmation(String? value) {
    if (value == null || value.isEmpty) {
      return 'Konfirmasi password wajib diisi.';
    }

    if (value != _newPasswordController.text) {
      return 'Konfirmasi password tidak sesuai.';
    }

    return null;
  }

  // Mengirim perubahan password ke backend.
  Future<void> _changePassword() async {
    final auth = context.read<AuthProvider>();

    if (_isSaving || auth.isLoading || !auth.isAuthenticated) {
      return;
    }

    FocusScope.of(context).unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(Icons.security_rounded),
          title: const Text('Ubah password?'),
          content: const Text(
            'Seluruh sesi akun akan diakhiri. '
            'Kamu perlu login kembali menggunakan '
            'password baru.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Ubah Password'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    if (_isSaving || auth.isLoading || !auth.isAuthenticated) {
      return;
    }

    // Menyiapkan repository untuk request password.
    final repository = ProfileApiRepository(
      apiClient: context.read<ApiClient>(),
    );

    final messenger = ScaffoldMessenger.of(context);

    final currentPassword = _currentPasswordController.text;
    final newPassword = _newPasswordController.text;
    final confirmation = _confirmationController.text;

    setState(() => _isSaving = true);

    final success = await auth.changePassword(
      request: () {
        return repository.changePassword(
          currentPassword: currentPassword,
          newPassword: newPassword,
          passwordConfirmation: confirmation,
        );
      },
    );

    if (!mounted) return;

    setState(() => _isSaving = false);

    // Router mengarahkan pengguna kembali ke login.
    if (success) {
      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmationController.clear();

      if (messenger.mounted) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text(
                'Password berhasil diubah. '
                'Silakan login kembali.',
              ),
            ),
          );
      }

      return;
    }

    if (!auth.isAuthenticated) return;

    // Menampilkan pesan validasi dari backend.
    final message =
        auth.fieldError('current_password') ??
        auth.fieldError('password') ??
        auth.fieldError('password_confirmation') ??
        auth.error ??
        'Gagal mengubah password.';

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmationController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();

    return PopScope(
      canPop: !_isSaving,
      child: Scaffold(
        appBar: AppBar(title: const Text('Ubah Password')),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Header keamanan akun.
                    Center(
                      child: Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withValues(
                            alpha: 0.12,
                          ),
                          borderRadius: BorderRadius.circular(28),
                        ),
                        child: Icon(
                          Icons.lock_person_outlined,
                          color: theme.colorScheme.primary,
                          size: 44,
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    Text(
                      'Amankan akunmu.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Gunakan password yang kuat '
                      'untuk melindungi akun RIDEON.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),

                    const SizedBox(height: 32),

                    // Input password lama.
                    AppTextField(
                      label: 'Password saat ini',
                      hint: 'Masukkan password saat ini',
                      controller: _currentPasswordController,
                      prefixIcon: Icons.lock_outline,
                      isPassword: true,
                      autocorrect: false,
                      enabled: !_isSaving,
                      validator: _validateCurrentPassword,
                      textInputAction: TextInputAction.next,
                    ),

                    const SizedBox(height: 20),

                    // Input password baru.
                    AppTextField(
                      label: 'Password baru',
                      hint: 'Minimal 8 karakter',
                      controller: _newPasswordController,
                      prefixIcon: Icons.password_rounded,
                      isPassword: true,
                      autocorrect: false,
                      enabled: !_isSaving,
                      validator: _validateNewPassword,
                      textInputAction: TextInputAction.next,
                    ),

                    const SizedBox(height: 20),

                    // Input konfirmasi password.
                    AppTextField(
                      label: 'Konfirmasi password',
                      hint: 'Ulangi password baru',
                      controller: _confirmationController,
                      prefixIcon: Icons.verified_user_outlined,
                      isPassword: true,
                      autocorrect: false,
                      enabled: !_isSaving,
                      validator: _validateConfirmation,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _changePassword(),
                    ),

                    const SizedBox(height: 24),

                    // Informasi keamanan sesi pengguna.
                    AppCard(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            color: theme.colorScheme.primary,
                          ),

                          const SizedBox(width: 12),

                          const Expanded(
                            child: Text(
                              'Setelah password berhasil diubah, '
                              'seluruh sesi akun akan diakhiri. '
                              'Silakan masuk kembali menggunakan '
                              'password baru.',
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Tombol menyimpan password.
                    AppButton(
                      label: 'Ubah Password',
                      icon: Icons.security_rounded,
                      isLoading: _isSaving,
                      loadingLabel: 'Memperbarui password...',
                      isDisabled: !auth.isAuthenticated || auth.isLoading,
                      onPressed: _changePassword,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
