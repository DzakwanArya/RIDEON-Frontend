import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_card.dart';

/// Menampilkan seluruh typography aplikasi.
class TypographyPreview extends StatelessWidget {
  const TypographyPreview({super.key});

  // Membuat contoh text style
  Widget _buildTextSample(
    BuildContext context,
    String label,
    TextStyle? style,
  ) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: style),
          AppSpacing.verticalXS,
          Text(
            '${style?.fontSize?.toStringAsFixed(0) ?? '-'} sp'
            ' | ${style?.fontWeight?.value ?? 400}',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;

    // Menentukan warna brand yang sesuai dengan surface aktif
    final brandColor = isDark ? AppColors.primaryLight : AppColors.primaryDark;

    // Daftar typography dari tema aktif
    final styles = <String, TextStyle?>{
      'Display Large': textTheme.displayLarge,
      'Display Medium': textTheme.displayMedium,
      'Display Small': textTheme.displaySmall,
      'Headline Large': textTheme.headlineLarge,
      'Headline Medium': textTheme.headlineMedium,
      'Headline Small': textTheme.headlineSmall,
      'Title Large': textTheme.titleLarge,
      'Title Medium': textTheme.titleMedium,
      'Title Small': textTheme.titleSmall,
      'Body Large': textTheme.bodyLarge,
      'Body Medium': textTheme.bodyMedium,
      'Body Small': textTheme.bodySmall,
      'Label Large': textTheme.labelLarge,
      'Label Medium': textTheme.labelMedium,
      'Label Small': textTheme.labelSmall,
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Informasi font utama
          Text('Plus Jakarta Sans', style: textTheme.titleLarge),
          Text('Primary font family RIDEON', style: textTheme.bodySmall),

          AppSpacing.verticalLG,
          const Divider(),

          // Menampilkan seluruh text style
          for (final entry in styles.entries) ...[
            _buildTextSample(context, entry.key, entry.value),
            const Divider(),
          ],

          // Typography khusus nominal keuangan
          _buildTextSample(
            context,
            'Rp130.000',
            AppTypography.currency(color: theme.colorScheme.onSurface),
          ),

          const Divider(),

          // Typography brand dengan warna yang mudah dibaca
          _buildTextSample(
            context,
            'RIDEON',
            AppTypography.brand(color: brandColor),
          ),
        ],
      ),
    );
  }
}
