import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Konfigurasi tipografi Design System RIDEON.
class AppTypography {
  AppTypography._();

  // Nama font sesuai registrasi pada pubspec.yaml
  static const String fontFamily = 'PlusJakartaSans';

  // Membuat style dasar menggunakan font lokal
  static TextStyle _style({
    required double fontSize,
    required FontWeight fontWeight,
    required double height,
    required Color color,
    double letterSpacing = 0,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      color: color,
      letterSpacing: letterSpacing,
    );
  }

  // Membuat TextTheme berdasarkan mode aplikasi
  static TextTheme textTheme({required bool isDark}) {
    final primaryColor = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;

    final secondaryColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return TextTheme(
      // Display untuk nominal keuangan dan teks besar
      displayLarge: _style(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        height: 1.2,
        color: primaryColor,
        letterSpacing: -1,
      ),
      displayMedium: _style(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 1.2,
        color: primaryColor,
        letterSpacing: -0.8,
      ),
      displaySmall: _style(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: primaryColor,
        letterSpacing: -0.5,
      ),

      // Headline untuk judul halaman
      headlineLarge: _style(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: primaryColor,
      ),
      headlineMedium: _style(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: primaryColor,
      ),
      headlineSmall: _style(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.4,
        color: primaryColor,
      ),

      // Title untuk judul kartu dan section
      titleLarge: _style(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: primaryColor,
      ),
      titleMedium: _style(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: primaryColor,
      ),
      titleSmall: _style(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: primaryColor,
      ),

      // Body untuk isi dan deskripsi teks
      bodyLarge: _style(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: primaryColor,
      ),
      bodyMedium: _style(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: primaryColor,
      ),
      bodySmall: _style(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: secondaryColor,
      ),

      // Label untuk tombol dan informasi tambahan
      labelLarge: _style(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: primaryColor,
      ),
      labelMedium: _style(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.4,
        color: secondaryColor,
      ),
      labelSmall: _style(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        height: 1.4,
        color: secondaryColor,
      ),
    );
  }

  // Style khusus nominal keuangan
  static TextStyle currency({
    double fontSize = 32,
    Color color = AppColors.lightTextPrimary,
  }) {
    return _style(
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      height: 1.2,
      color: color,
      letterSpacing: -0.5,
    );
  }

  // Style khusus identitas brand RIDEON
  static TextStyle brand({
    double fontSize = 32,
    Color color = AppColors.primary,
  }) {
    return _style(
      fontSize: fontSize,
      fontWeight: FontWeight.w800,
      height: 1.2,
      color: color,
      letterSpacing: 1.5,
    );
  }

  // Style khusus teks tombol
  static TextStyle button({Color color = AppColors.onPrimary}) {
    return _style(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.4,
      color: color,
    );
  }
}
