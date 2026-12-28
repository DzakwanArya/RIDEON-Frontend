import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';

import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_text_field.dart';

// Status hasil validasi form
enum _FormPreviewStatus { initial, valid, invalid }

/// Widget simulasi validasi form RIDEON.
class InteractiveFormPreview extends StatefulWidget {
  const InteractiveFormPreview({super.key});

  @override
  State<InteractiveFormPreview> createState() => _InteractiveFormPreviewState();
}

class _InteractiveFormPreviewState extends State<InteractiveFormPreview> {
  // Key untuk mengakses state form
  final _formKey = GlobalKey<FormState>();

  // Controller untuk setiap input
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();

  // State validasi form
  _FormPreviewStatus _status = _FormPreviewStatus.initial;

  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  // Melepaskan controller ketika widget ditutup
  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _amountController.dispose();
    _notesController.dispose();

    super.dispose();
  }

  // Validasi nama lengkap
  String? _validateName(String? value) {
    final name = value?.trim() ?? '';

    if (name.isEmpty) {
      return 'Nama wajib diisi';
    }

    if (name.length < 3) {
      return 'Nama minimal 3 karakter';
    }

    return null;
  }

  // Validasi format email
  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';

    if (email.isEmpty) {
      return 'Email wajib diisi';
    }

    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

    if (!emailRegex.hasMatch(email)) {
      return 'Format email tidak valid';
    }

    return null;
  }

  // Validasi password
  String? _validatePassword(String? value) {
    final password = value ?? '';

    if (password.trim().isEmpty) {
      return 'Password wajib diisi';
    }

    if (password.length < 8) {
      return 'Password minimal 8 karakter';
    }

    return null;
  }

  // Validasi nominal pendapatan
  String? _validateAmount(String? value) {
    final amount = value?.trim() ?? '';

    if (amount.isEmpty) {
      return 'Nominal wajib diisi';
    }

    final parsedAmount = int.tryParse(amount);

    if (parsedAmount == null) {
      return 'Nominal harus berupa angka';
    }

    if (parsedAmount <= 0) {
      return 'Nominal harus lebih dari 0';
    }

    return null;
  }

  // Validasi catatan opsional
  String? _validateNotes(String? value) {
    final notes = value ?? '';

    if (notes.length > 200) {
      return 'Catatan maksimal 200 karakter';
    }

    return null;
  }

  // Mengembalikan status ketika input berubah
  void _handleFieldChanged(String value) {
    if (_status == _FormPreviewStatus.initial) {
      return;
    }

    setState(() {
      _status = _FormPreviewStatus.initial;
    });
  }

  // Menampilkan notifikasi simulasi
  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // Menjalankan validasi seluruh input
  void _validateForm() {
    FocusScope.of(context).unfocus();

    final isValid = _formKey.currentState?.validate() ?? false;

    setState(() {
      _autovalidateMode = AutovalidateMode.onUserInteraction;

      _status = isValid ? _FormPreviewStatus.valid : _FormPreviewStatus.invalid;
    });

    if (!isValid) {
      _showMessage('Periksa kembali input form!');

      return;
    }

    // Data hanya digunakan untuk simulasi
    _showMessage('Validasi berhasil! Seluruh input valid.');
  }

  // Mengosongkan input dan status validasi
  void _resetForm() {
    FocusScope.of(context).unfocus();

    setState(() {
      _autovalidateMode = AutovalidateMode.disabled;
      _status = _FormPreviewStatus.initial;
    });

    _nameController.clear();
    _emailController.clear();
    _passwordController.clear();
    _amountController.clear();
    _notesController.clear();

    _formKey.currentState?.reset();

    _showMessage('Form berhasil direset.');
  }

  // Menampilkan informasi status form
  Widget _buildFormStatus(BuildContext context) {
    final theme = Theme.of(context);

    final isDark = theme.brightness == Brightness.dark;

    late final String message;
    late final IconData icon;
    late final Color foregroundColor;
    late final Color backgroundColor;

    switch (_status) {
      case _FormPreviewStatus.initial:
        message = 'Status: Belum divalidasi';
        icon = Icons.info_outline_rounded;
        foregroundColor = theme.colorScheme.onSurfaceVariant;
        backgroundColor = theme.colorScheme.surfaceContainerHighest;
        break;

      case _FormPreviewStatus.valid:
        message = 'Status: Form valid';
        icon = Icons.check_circle_outline_rounded;
        foregroundColor = isDark
            ? AppColors.primaryLight
            : AppColors.primaryDark;
        backgroundColor = isDark
            ? AppColors.darkIncomeCard
            : AppColors.successContainer;
        break;

      case _FormPreviewStatus.invalid:
        message = 'Status: Form tidak valid';
        icon = Icons.error_outline_rounded;
        foregroundColor = theme.colorScheme.onErrorContainer;
        backgroundColor = theme.colorScheme.errorContainer;
        break;
    }

    // Mengumumkan perubahan status melalui live region
    return Semantics(
      container: true,
      liveRegion: true,
      label: message,

      // Mencegah duplikasi label dari konten visual
      excludeSemantics: true,

      child: Container(
        width: double.infinity,
        padding: AppSpacing.cardInsets,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: AppRadius.radiusMD,
        ),
        child: Row(
          children: [
            Icon(icon, color: foregroundColor, size: 22),

            AppSpacing.horizontalSM,

            Expanded(
              child: Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: foregroundColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      child: Form(
        key: _formKey,
        autovalidateMode: _autovalidateMode,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Interactive Form', style: theme.textTheme.titleMedium),

            AppSpacing.verticalXS,

            Text(
              'Simulasi validasi input menggunakan '
              'reusable AppTextField.',
              style: theme.textTheme.bodySmall,
            ),

            AppSpacing.verticalLG,

            // Input nama lengkap
            AppTextField(
              label: 'Nama Lengkap',
              hint: 'Masukkan nama lengkap',
              controller: _nameController,
              prefixIcon: Icons.person_outline_rounded,
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.next,
              autovalidateMode: _autovalidateMode,
              validator: _validateName,
              onChanged: _handleFieldChanged,
            ),

            AppSpacing.verticalLG,

            // Input email
            AppTextField(
              label: 'Email',
              hint: 'driver@example.com',
              controller: _emailController,
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              autovalidateMode: _autovalidateMode,
              validator: _validateEmail,
              onChanged: _handleFieldChanged,
            ),

            AppSpacing.verticalLG,

            // Input password dengan show/hide
            AppTextField(
              label: 'Password',
              hint: 'Minimal 8 karakter',
              controller: _passwordController,
              prefixIcon: Icons.lock_outline_rounded,
              isPassword: true,
              autocorrect: false,
              textInputAction: TextInputAction.next,
              autovalidateMode: _autovalidateMode,
              validator: _validatePassword,
              onChanged: _handleFieldChanged,
            ),

            AppSpacing.verticalLG,

            // Input nominal khusus angka
            AppTextField(
              label: 'Nominal Pendapatan',
              hint: '150000',
              controller: _amountController,
              prefixText: 'Rp ',
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(13),
              ],
              autovalidateMode: _autovalidateMode,
              validator: _validateAmount,
              onChanged: _handleFieldChanged,
            ),

            AppSpacing.verticalLG,

            // Input catatan opsional
            AppTextField(
              label: 'Catatan',
              hint: 'Tambahkan catatan transaksi',
              controller: _notesController,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              maxLines: 3,
              maxLength: 200,
              autovalidateMode: _autovalidateMode,
              validator: _validateNotes,
              onChanged: _handleFieldChanged,
            ),

            AppSpacing.verticalXL,

            // Tombol validasi seluruh input
            AppButton(
              label: 'Validasi Form',
              icon: Icons.check_circle_outline_rounded,
              onPressed: _validateForm,
            ),

            AppSpacing.verticalMD,

            // Tombol reset seluruh input
            AppButton(
              label: 'Reset Form',
              icon: Icons.refresh_rounded,
              variant: AppButtonVariant.outlined,
              onPressed: _resetForm,
            ),

            AppSpacing.verticalLG,

            _buildFormStatus(context),
          ],
        ),
      ),
    );
  }
}
