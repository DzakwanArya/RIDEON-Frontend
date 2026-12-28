import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rideon/core/theme/app_colors.dart';
import 'package:rideon/core/theme/app_radius.dart';
import 'package:rideon/core/theme/app_theme.dart';
import 'package:rideon/core/theme/app_typography.dart';

void main() {
  group('RIDEON App Theme', () {
    // Memastikan Light Theme menggunakan brightness yang benar
    test('Light theme menggunakan Brightness.light', () {
      expect(AppTheme.lightTheme.brightness, Brightness.light);
    });

    // Memastikan Dark Theme menggunakan brightness yang benar
    test('Dark theme menggunakan Brightness.dark', () {
      expect(AppTheme.darkTheme.brightness, Brightness.dark);
    });

    // Memastikan kedua tema menggunakan Material Design 3
    test('Light dan dark theme menggunakan Material 3', () {
      expect(AppTheme.lightTheme.useMaterial3, isTrue);
      expect(AppTheme.darkTheme.useMaterial3, isTrue);
    });

    // Memastikan warna utama sesuai Design System
    test('Primary color sesuai AppColors', () {
      expect(AppTheme.lightTheme.colorScheme.primary, AppColors.primary);

      expect(AppTheme.darkTheme.colorScheme.primary, AppColors.primary);
    });

    // Memastikan background Light Mode sesuai konfigurasi
    test('Light theme menggunakan light background', () {
      expect(
        AppTheme.lightTheme.scaffoldBackgroundColor,
        AppColors.lightBackground,
      );
    });

    // Memastikan background Dark Mode sesuai konfigurasi
    test('Dark theme menggunakan dark background', () {
      expect(
        AppTheme.darkTheme.scaffoldBackgroundColor,
        AppColors.darkBackground,
      );
    });

    // Memastikan kedua tema menggunakan font lokal
    test('Tema menggunakan font Plus Jakarta Sans', () {
      expect(
        AppTheme.lightTheme.textTheme.bodyMedium?.fontFamily,
        AppTypography.fontFamily,
      );

      expect(
        AppTheme.darkTheme.textTheme.bodyMedium?.fontFamily,
        AppTypography.fontFamily,
      );
    });

    // Memastikan warna teks menyesuaikan mode aplikasi
    test('Warna teks sesuai mode aplikasi', () {
      expect(
        AppTheme.lightTheme.textTheme.bodyMedium?.color,
        AppColors.lightTextPrimary,
      );

      expect(
        AppTheme.darkTheme.textTheme.bodyMedium?.color,
        AppColors.darkTextPrimary,
      );
    });

    // Memastikan radius kartu sesuai Design System
    test('Card menggunakan radius yang sesuai', () {
      final shape = AppTheme.lightTheme.cardTheme.shape;

      expect(shape, isA<RoundedRectangleBorder>());

      final roundedShape = shape as RoundedRectangleBorder;

      expect(roundedShape.borderRadius, AppRadius.cardRadius);
    });

    // Memastikan ukuran tipografi nominal keuangan
    test('Currency menggunakan font weight bold', () {
      final style = AppTypography.currency();

      expect(style.fontSize, 32);
      expect(style.fontWeight, FontWeight.w700);
      expect(style.fontFamily, AppTypography.fontFamily);
    });
  });
}
