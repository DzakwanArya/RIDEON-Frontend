import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_elevation.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_card.dart';

/// Menampilkan variasi radius dan elevation.
class RadiusPreview extends StatelessWidget {
  const RadiusPreview({super.key});

  // Membuat sampel border radius
  Widget _buildRadiusItem(BuildContext context, String label, double radius) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkExpenseCard
                : AppColors.secondaryContainer,
            borderRadius: BorderRadius.circular(radius),
          ),
        ),
        AppSpacing.verticalSM,
        Text(label, style: theme.textTheme.labelMedium),
      ],
    );
  }

  // Membuat sampel shadow
  Widget _buildElevationItem(
    BuildContext context,
    String label,
    List<BoxShadow> shadows,
  ) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 100,
          height: 72,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: AppRadius.cardRadius,
            border: Border.all(color: theme.colorScheme.outlineVariant),
            boxShadow: shadows,
          ),
          child: Icon(
            Icons.layers_outlined,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        AppSpacing.verticalMD,
        Text(label, style: theme.textTheme.labelMedium),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    const radiuses = <String, double>{
      '0 dp': AppRadius.none,
      '4 dp': AppRadius.xs,
      '8 dp': AppRadius.sm,
      '12 dp': AppRadius.md,
      '16 dp': AppRadius.lg,
      '24 dp': AppRadius.xl,
      '32 dp': AppRadius.xxl,
      'Full': AppRadius.full,
    };

    final elevations = <String, List<BoxShadow>>{
      'None': AppElevation.none,
      'Small': AppElevation.small(isDark: isDark),
      'Medium': AppElevation.medium(isDark: isDark),
      'Large': AppElevation.large(isDark: isDark),
      'Primary Glow': AppElevation.primaryGlow(isDark: isDark),
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Preview border radius
          Text('Border Radius', style: theme.textTheme.titleMedium),
          AppSpacing.verticalLG,

          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.lg,
            children: [
              for (final entry in radiuses.entries)
                _buildRadiusItem(context, entry.key, entry.value),
            ],
          ),

          AppSpacing.verticalXL,
          const Divider(),
          AppSpacing.verticalLG,

          // Preview elevation dan shadow
          Text('Elevation & Shadow', style: theme.textTheme.titleMedium),
          AppSpacing.verticalLG,

          Wrap(
            spacing: AppSpacing.xl,
            runSpacing: AppSpacing.xl,
            children: [
              for (final entry in elevations.entries)
                _buildElevationItem(context, entry.key, entry.value),
            ],
          ),
        ],
      ),
    );
  }
}
