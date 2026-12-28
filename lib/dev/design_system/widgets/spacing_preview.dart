import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_card.dart';

/// Menampilkan skala spacing aplikasi.
class SpacingPreview extends StatelessWidget {
  const SpacingPreview({super.key});

  // Membuat visualisasi ukuran spacing
  Widget _buildSpacingItem(BuildContext context, String label, double value) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          SizedBox(
            width: 56,
            child: Text(label, style: theme.textTheme.labelLarge),
          ),
          SizedBox(
            width: 52,
            child: Text(
              '${value.toStringAsFixed(0)} dp',
              style: theme.textTheme.bodySmall,
            ),
          ),

          // Menampilkan panjang spacing
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: value * 2,
                height: 16,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.primaryLight : AppColors.primary,
                  borderRadius: AppRadius.radiusXS,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Mengambil nilai dari design tokens
    const spacings = <String, double>{
      'XXS': AppSpacing.xxs,
      'XS': AppSpacing.xs,
      'SM': AppSpacing.sm,
      'MD': AppSpacing.md,
      'LG': AppSpacing.lg,
      'XL': AppSpacing.xl,
      'XXL': AppSpacing.xxl,
      'XXXL': AppSpacing.xxxl,
      'Huge': AppSpacing.huge,
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final entry in spacings.entries)
            _buildSpacingItem(context, entry.key, entry.value),
        ],
      ),
    );
  }
}
