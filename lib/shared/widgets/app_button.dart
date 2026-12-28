import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

/// Variasi tombol yang tersedia pada RIDEON.
enum AppButtonVariant { primary, secondary, outlined, text, danger }

/// Komponen tombol reusable aplikasi RIDEON.
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool isDisabled;
  final bool fullWidth;
  final String loadingLabel;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.isDisabled = false,
    this.fullWidth = true,
    this.loadingLabel = 'Memproses...',
  });

  // Memeriksa apakah tombol dapat ditekan
  bool get _isEnabled => !isLoading && !isDisabled && onPressed != null;

  // Menentukan warna konten berdasarkan variasi tombol
  Color _foregroundColor(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    switch (variant) {
      case AppButtonVariant.primary:
        return AppColors.onPrimary;

      case AppButtonVariant.secondary:
        return AppColors.onSecondary;

      case AppButtonVariant.danger:
        return theme.colorScheme.onError;

      case AppButtonVariant.outlined:
      case AppButtonVariant.text:
        return isDark ? AppColors.primaryLight : AppColors.primaryDark;
    }
  }

  // Membuat isi tombol dan indikator loading
  Widget _buildContent(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: _foregroundColor(context),
            ),
          ),
          AppSpacing.horizontalSM,
        ] else if (icon != null) ...[
          Icon(icon, size: 20),
          AppSpacing.horizontalSM,
        ],

        Flexible(
          child: Text(
            isLoading ? loadingLabel : label,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  // Membuat style khusus Filled Button
  ButtonStyle _filledStyle(
    BuildContext context, {
    required Color background,
    required Color foreground,
  }) {
    return FilledButton.styleFrom(
      backgroundColor: background,
      foregroundColor: foreground,

      // Mempertahankan warna tombol saat loading
      disabledBackgroundColor: isLoading ? background : null,
      disabledForegroundColor: isLoading ? foreground : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final VoidCallback? action = _isEnabled ? onPressed : null;

    final content = _buildContent(context);

    late final Widget button;

    // Menentukan jenis tombol berdasarkan variant
    switch (variant) {
      case AppButtonVariant.primary:
        button = FilledButton(
          onPressed: action,
          style: _filledStyle(
            context,
            background: AppColors.primary,
            foreground: AppColors.onPrimary,
          ),
          child: content,
        );
        break;

      case AppButtonVariant.secondary:
        button = FilledButton(
          onPressed: action,
          style: _filledStyle(
            context,
            background: AppColors.secondary,
            foreground: AppColors.onSecondary,
          ),
          child: content,
        );
        break;

      case AppButtonVariant.outlined:
        button = OutlinedButton(onPressed: action, child: content);
        break;

      case AppButtonVariant.text:
        button = TextButton(onPressed: action, child: content);
        break;

      case AppButtonVariant.danger:
        button = FilledButton(
          onPressed: action,
          style: _filledStyle(
            context,
            background: theme.colorScheme.error,
            foreground: theme.colorScheme.onError,
          ),
          child: content,
        );
        break;
    }

    // Mengatur lebar tombol sesuai kebutuhan
    return SizedBox(width: fullWidth ? double.infinity : null, child: button);
  }
}
