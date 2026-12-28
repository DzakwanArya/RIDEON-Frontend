import 'package:flutter/material.dart';

import '../../core/theme/app_elevation.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';

/// Komponen kartu reusable aplikasi RIDEON.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final Color? backgroundColor;
  final Color? borderColor;
  final BorderRadius borderRadius;

  final bool showBorder;
  final bool showShadow;

  final double? width;
  final double? height;

  final VoidCallback? onTap;

  const AppCard({
    super.key,
    required this.child,
    this.padding = AppSpacing.cardInsets,
    this.margin = EdgeInsets.zero,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius = AppRadius.cardRadius,
    this.showBorder = true,
    this.showShadow = false,
    this.width,
    this.height,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Menentukan status interaktif kartu
    final isInteractive = onTap != null;

    // Menentukan warna kartu berdasarkan tema
    final cardColor =
        backgroundColor ?? theme.cardTheme.color ?? theme.colorScheme.surface;

    final cardBorderColor = borderColor ?? theme.colorScheme.outlineVariant;

    // Membuat bentuk kartu dan border
    final cardShape = RoundedRectangleBorder(
      borderRadius: borderRadius,
      side: showBorder ? BorderSide(color: cardBorderColor) : BorderSide.none,
    );

    // Mempertahankan ripple dan aksi interaksi kartu
    final cardContent = InkWell(
      onTap: onTap,
      borderRadius: borderRadius,
      child: Padding(padding: padding, child: child),
    );

    return Container(
      width: width,
      height: height,
      margin: margin,

      // Menambahkan shadow jika diperlukan
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: showShadow
            ? AppElevation.small(isDark: isDark)
            : AppElevation.none,
      ),

      // Material mendukung ripple effect pada kartu
      child: Material(
        color: cardColor,
        shape: cardShape,
        clipBehavior: Clip.antiAlias,

        // Mengisolasi semantic node kartu interaktif
        child: isInteractive
            ? Semantics(
                container: true,
                button: true,
                enabled: true,
                child: cardContent,
              )
            : cardContent,
      ),
    );
  }
}
