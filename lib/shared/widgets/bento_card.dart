import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import 'app_card.dart';

/// Variasi kartu ringkasan aplikasi RIDEON.
enum BentoCardVariant { balance, income, expense, tip, service, neutral }

/// Komponen kartu Bento UI aplikasi RIDEON.
class BentoCard extends StatelessWidget {
  final String title;
  final String value;
  final String? subtitle;
  final IconData icon;

  final BentoCardVariant variant;

  final double? width;
  final double? height;
  final double valueFontSize;

  final EdgeInsetsGeometry padding;

  final bool showArrow;
  final bool showShadow;

  final VoidCallback? onTap;

  const BentoCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    this.subtitle,
    this.variant = BentoCardVariant.neutral,
    this.width,
    this.height,
    this.valueFontSize = 24,
    this.padding = AppSpacing.cardInsets,
    this.showArrow = true,
    this.showShadow = false,
    this.onTap,
  });

  // Menentukan warna background berdasarkan variant
  Color _backgroundColor(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    switch (variant) {
      case BentoCardVariant.balance:
        return const Color(0xFF14532D);

      case BentoCardVariant.income:
        return isDark ? AppColors.darkIncomeCard : AppColors.lightIncomeCard;

      case BentoCardVariant.expense:
        return isDark ? AppColors.darkExpenseCard : AppColors.lightExpenseCard;

      case BentoCardVariant.tip:
        return isDark ? AppColors.darkTipCard : AppColors.lightTipCard;

      case BentoCardVariant.service:
        return isDark ? AppColors.darkServiceCard : AppColors.lightServiceCard;

      case BentoCardVariant.neutral:
        return theme.colorScheme.surface;
    }
  }

  // Menentukan warna konten agar kontras dengan background
  Color _foregroundColor(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    switch (variant) {
      case BentoCardVariant.balance:
        return AppColors.white;

      case BentoCardVariant.income:
        return isDark ? const Color(0xFFBBF7D0) : const Color(0xFF14532D);

      case BentoCardVariant.expense:
        return isDark ? const Color(0xFFDDD6FE) : const Color(0xFF4C1D95);

      case BentoCardVariant.tip:
        return isDark ? const Color(0xFF99F6E4) : const Color(0xFF115E59);

      case BentoCardVariant.service:
        return isDark ? const Color(0xFFFDE68A) : const Color(0xFF92400E);

      case BentoCardVariant.neutral:
        return theme.colorScheme.onSurface;
    }
  }

  // Menentukan warna teks informasi tambahan
  Color _secondaryColor(BuildContext context) {
    if (variant == BentoCardVariant.balance) {
      return const Color(0xFFBBF7D0);
    }

    if (variant == BentoCardVariant.neutral) {
      return Theme.of(context).colorScheme.onSurfaceVariant;
    }

    return _foregroundColor(context);
  }

  // Menentukan warna ikon berdasarkan jenis kartu
  Color _iconColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    switch (variant) {
      case BentoCardVariant.balance:
        return AppColors.primaryLight;

      case BentoCardVariant.income:
        return isDark ? AppColors.primaryLight : AppColors.primaryDark;

      case BentoCardVariant.expense:
        return isDark ? AppColors.secondaryLight : AppColors.secondaryDark;

      case BentoCardVariant.tip:
        return isDark ? const Color(0xFF99F6E4) : const Color(0xFF115E59);

      case BentoCardVariant.service:
        return isDark ? const Color(0xFFFCD34D) : const Color(0xFF92400E);

      case BentoCardVariant.neutral:
        return Theme.of(context).colorScheme.onSurfaceVariant;
    }
  }

  // Membuat bagian ikon dan indikator navigasi
  Widget _buildHeader(BuildContext context) {
    final iconColor = _iconColor(context);

    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.12),
            borderRadius: AppRadius.radiusMD,
          ),
          alignment: Alignment.center,
          child: Icon(icon, color: iconColor, size: 24),
        ),

        const Spacer(),

        if (showArrow && onTap != null)
          Icon(
            Icons.arrow_outward_rounded,
            size: 20,
            color: _secondaryColor(context),
          ),
      ],
    );
  }

  // Membuat konten informasi kartu
  Widget _buildContent(BuildContext context) {
    final theme = Theme.of(context);
    final foregroundColor = _foregroundColor(context);
    final secondaryColor = _secondaryColor(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildHeader(context),

        AppSpacing.verticalLG,

        // Judul informasi
        Text(
          title,
          style: theme.textTheme.labelLarge?.copyWith(color: secondaryColor),
        ),

        AppSpacing.verticalXS,

        // Nominal atau nilai utama kartu
        Text(
          value,
          style: AppTypography.currency(
            fontSize: valueFontSize,
            color: foregroundColor,
          ),
        ),

        // Informasi tambahan bersifat opsional
        if (subtitle != null) ...[
          AppSpacing.verticalSM,
          Text(
            subtitle!,
            style: theme.textTheme.bodySmall?.copyWith(color: secondaryColor),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isBalance = variant == BentoCardVariant.balance;

    // Menentukan status interaktif kartu
    final isInteractive = onTap != null;

    // Mempertahankan ripple dan callback kartu
    final cardContent = InkWell(
      onTap: onTap,
      borderRadius: AppRadius.bentoRadius,
      child: Padding(padding: padding, child: _buildContent(context)),
    );

    return AppCard(
      width: width,
      height: height,
      padding: EdgeInsets.zero,
      backgroundColor: _backgroundColor(context),
      borderRadius: AppRadius.bentoRadius,
      showBorder: variant == BentoCardVariant.neutral,
      showShadow: showShadow,

      // Gradient dan ripple menggunakan Material
      child: Ink(
        decoration: BoxDecoration(
          gradient: isBalance ? AppColors.balanceGradient : null,
          borderRadius: AppRadius.bentoRadius,
        ),

        // Memberikan button role hanya pada kartu interaktif
        child: isInteractive
            ? Semantics(button: true, enabled: true, child: cardContent)
            : cardContent,
      ),
    );
  }
}
