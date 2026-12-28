import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';

/// Container untuk setiap section design system.
class PreviewSection extends StatelessWidget {
  final String number;
  final String title;
  final String? description;
  final Widget child;

  const PreviewSection({
    super.key,
    required this.number,
    required this.title,
    required this.child,
    this.description,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header section
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkIncomeCard
                    : AppColors.lightIncomeCard,
                borderRadius: AppRadius.radiusMD,
              ),
              child: Text(
                number,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: isDark
                      ? AppColors.primaryLight
                      : AppColors.primaryDark,
                ),
              ),
            ),
            AppSpacing.horizontalMD,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleLarge),
                  if (description != null) ...[
                    AppSpacing.verticalXS,
                    Text(description!, style: theme.textTheme.bodySmall),
                  ],
                ],
              ),
            ),
          ],
        ),

        AppSpacing.verticalLG,

        // Konten utama section
        child,

        AppSpacing.verticalXXL,
      ],
    );
  }
}
