import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';

// Model sederhana untuk informasi detail
class CardDetailItem {
  final String label;
  final String value;
  final bool isHighlighted;

  const CardDetailItem({
    required this.label,
    required this.value,
    this.isHighlighted = false,
  });
}

/// Modal khusus simulasi detail AppCard dan BentoCard.
class CardDetailPreview extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final List<CardDetailItem> items;

  const CardDetailPreview({
    super.key,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.items,
  });

  // Membuka modal detail dari halaman preview
  static Future<void> show(
    BuildContext context, {
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
    required List<CardDetailItem> items,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.bottomSheetRadius,
      ),
      builder: (context) {
        return CardDetailPreview(
          title: title,
          value: value,
          subtitle: subtitle,
          icon: icon,
          accentColor: accentColor,
          items: items,
        );
      },
    );
  }

  // Menampilkan satu baris informasi detail
  Widget _buildDetailItem(BuildContext context, CardDetailItem item) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              item.label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),

          AppSpacing.horizontalMD,

          Flexible(
            child: Text(
              item.value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: item.isHighlighted
                    ? accentColor
                    : theme.colorScheme.onSurface,
                fontWeight: item.isHighlighted
                    ? FontWeight.w700
                    : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Menampilkan informasi utama modal
  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.12),
            borderRadius: AppRadius.radiusXL,
          ),
          child: Icon(icon, color: accentColor, size: 36),
        ),

        AppSpacing.verticalLG,

        Text(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),

        AppSpacing.verticalSM,

        Text(
          value,
          textAlign: TextAlign.center,
          style: AppTypography.currency(fontSize: 28, color: accentColor),
        ),

        AppSpacing.verticalXS,

        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pagePadding,
          AppSpacing.xs,
          AppSpacing.pagePadding,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header informasi utama
            _buildHeader(context),

            AppSpacing.verticalXL,

            // Rincian informasi card
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Detail Informasi', style: theme.textTheme.titleMedium),

                  AppSpacing.verticalSM,

                  for (int index = 0; index < items.length; index++) ...[
                    _buildDetailItem(context, items[index]),

                    if (index < items.length - 1) const Divider(height: 1),
                  ],
                ],
              ),
            ),

            AppSpacing.verticalLG,

            // Informasi bahwa data hanya simulasi
            Container(
              padding: AppSpacing.cardInsets,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: AppRadius.radiusMD,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 20,
                    color: theme.brightness == Brightness.dark
                        ? AppColors.primaryLight
                        : AppColors.primaryDark,
                  ),

                  AppSpacing.horizontalSM,

                  Expanded(
                    child: Text(
                      'Data ini hanya digunakan untuk '
                      'simulasi Design System RIDEON.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),

            AppSpacing.verticalXL,

            // Menutup modal detail
            AppButton(
              label: 'Tutup',
              icon: Icons.close_rounded,
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
