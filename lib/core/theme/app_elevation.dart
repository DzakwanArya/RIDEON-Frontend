import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Standar elevation dan bayangan komponen RIDEON.
class AppElevation {
  AppElevation._();

  // Tingkatan elevation Material Design 3
  static const double level0 = 0;
  static const double level1 = 1;
  static const double level2 = 3;
  static const double level3 = 6;
  static const double level4 = 8;
  static const double level5 = 12;

  // Elevation berdasarkan jenis komponen
  static const double appBar = level0;
  static const double card = level0;
  static const double bentoCard = level0;
  static const double button = level0;
  static const double navigationBar = level2;
  static const double floatingActionButton = level3;
  static const double dialog = level3;
  static const double bottomSheet = level2;
  static const double dropdown = level2;

  // Komponen tanpa bayangan
  static const List<BoxShadow> none = [];

  // Bayangan ringan
  static List<BoxShadow> small({bool isDark = false}) {
    return [
      BoxShadow(
        color: AppColors.black.withValues(alpha: isDark ? 0.20 : 0.05),
        blurRadius: 8,
        offset: const Offset(0, 2),
      ),
    ];
  }

  // Bayangan sedang
  static List<BoxShadow> medium({bool isDark = false}) {
    return [
      BoxShadow(
        color: AppColors.black.withValues(alpha: isDark ? 0.30 : 0.08),
        blurRadius: 16,
        offset: const Offset(0, 4),
      ),
    ];
  }

  // Bayangan besar untuk komponen mengambang
  static List<BoxShadow> large({bool isDark = false}) {
    return [
      BoxShadow(
        color: AppColors.black.withValues(alpha: isDark ? 0.40 : 0.12),
        blurRadius: 24,
        offset: const Offset(0, 8),
      ),
    ];
  }

  // Bayangan khusus tombol utama
  static List<BoxShadow> primaryGlow({bool isDark = false}) {
    return [
      BoxShadow(
        color: AppColors.primary.withValues(alpha: isDark ? 0.20 : 0.15),
        blurRadius: 16,
        offset: const Offset(0, 4),
      ),
    ];
  }
}
