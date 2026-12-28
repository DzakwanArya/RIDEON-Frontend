import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import 'app_button.dart';

/// Komponen reusable untuk kondisi data kosong.
class AppEmptyState extends StatelessWidget {
  final String title;
  final String description;

  final IconData icon;
  final Color? iconColor;
  final Color? iconBackgroundColor;

  final Widget? illustration;

  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;

  final AppButtonVariant actionVariant;

  final bool compact;
  final EdgeInsetsGeometry padding;

  const AppEmptyState({
    super.key,
    required this.title,
    required this.description,
    this.icon = Icons.inbox_outlined,
    this.iconColor,
    this.iconBackgroundColor,
    this.illustration,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.actionVariant = AppButtonVariant.primary,
    this.compact = false,
    this.padding = AppSpacing.pageInsets,
  });

  // Menentukan warna ikon berdasarkan tema
  Color _resolveIconColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return iconColor ??
        (isDark ? AppColors.primaryLight : AppColors.primaryDark);
  }

  // Menentukan warna background ikon
  Color _resolveBackgroundColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return iconBackgroundColor ??
        (isDark ? AppColors.darkIncomeCard : AppColors.lightIncomeCard);
  }

  // Membuat ikon atau ilustrasi empty state
  Widget _buildIllustration(BuildContext context) {
    if (illustration != null) {
      return illustration!;
    }

    final double containerSize = compact ? 72 : 104;
    final double iconSize = compact ? 32 : 48;

    return Container(
      width: containerSize,
      height: containerSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _resolveBackgroundColor(context),
        borderRadius: compact ? AppRadius.radiusLG : AppRadius.radiusXXL,
      ),
      child: Icon(icon, size: iconSize, color: _resolveIconColor(context)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Memeriksa ketersediaan tombol aksi
    final hasAction = actionLabel != null && onAction != null;

    return Center(
      child: Padding(
        padding: padding,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Ikon atau ilustrasi
              _buildIllustration(context),

              SizedBox(height: compact ? AppSpacing.md : AppSpacing.xl),

              // Judul kondisi data kosong
              Text(
                title,
                textAlign: TextAlign.center,
                style: compact
                    ? theme.textTheme.titleMedium
                    : theme.textTheme.titleLarge,
              ),

              AppSpacing.verticalSM,

              // Penjelasan kepada pengguna
              Text(
                description,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),

              // Tombol aksi bersifat opsional
              if (hasAction) ...[
                SizedBox(height: compact ? AppSpacing.lg : AppSpacing.xl),
                AppButton(
                  label: actionLabel!,
                  icon: actionIcon,
                  variant: actionVariant,
                  fullWidth: false,
                  onPressed: onAction,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
