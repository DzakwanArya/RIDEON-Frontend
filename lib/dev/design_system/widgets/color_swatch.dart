import 'package:flutter/material.dart';

import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_card.dart';

/// Menampilkan sampel warna dan kode HEX.
class ColorSwatchPreview extends StatelessWidget {
  final String name;
  final Color color;

  const ColorSwatchPreview({
    super.key,
    required this.name,
    required this.color,
  });

  // Mengubah nilai warna menjadi kode HEX
  String get _hexCode {
    final hex = color
        .toARGB32()
        .toRadixString(16)
        .padLeft(8, '0')
        .toUpperCase();

    return '#${hex.substring(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sampel warna
          Container(
            width: double.infinity,
            height: 72,
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.card),
              ),
            ),
          ),

          // Informasi warna
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: theme.textTheme.titleSmall),
                AppSpacing.verticalXS,
                Text(_hexCode, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
