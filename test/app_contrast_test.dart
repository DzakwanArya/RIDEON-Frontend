import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rideon/core/theme/app_colors.dart';
import 'package:rideon/core/theme/app_theme.dart';

// Batas minimum contrast berdasarkan WCAG 2.2 AA
const double _normalTextContrast = 4.5;
const double _largeTextContrast = 3.0;
const double _nonTextContrast = 3.0;

// Menghitung contrast ratio berdasarkan relative luminance
double _contrastRatio(Color foreground, Color background) {
  final foregroundLuminance = foreground.computeLuminance();
  final backgroundLuminance = background.computeLuminance();

  final lighter = foregroundLuminance > backgroundLuminance
      ? foregroundLuminance
      : backgroundLuminance;

  final darker = foregroundLuminance < backgroundLuminance
      ? foregroundLuminance
      : backgroundLuminance;

  return (lighter + 0.05) / (darker + 0.05);
}

// Memeriksa contrast ratio dan menampilkan alasan ketika test gagal
void _expectContrast({
  required String name,
  required Color foreground,
  required Color background,
  double minimum = _normalTextContrast,
}) {
  final ratio = _contrastRatio(foreground, background);

  expect(
    ratio,
    greaterThanOrEqualTo(minimum),
    reason:
        '$name memiliki contrast ratio '
        '${ratio.toStringAsFixed(3)}:1, '
        'sedangkan minimum adalah $minimum:1.',
  );
}

// Menghitung warna background setelah alpha blending
Color _blendBackground({
  required Color foreground,
  required Color background,
  double opacity = 0.12,
}) {
  return Color.alphaBlend(foreground.withValues(alpha: opacity), background);
}

void main() {
  final lightTheme = AppTheme.lightTheme;
  final darkTheme = AppTheme.darkTheme;

  final lightScheme = lightTheme.colorScheme;
  final darkScheme = darkTheme.colorScheme;

  group('Contrast Calculation', () {
    // CTR-01: Memastikan contrast maksimum hitam dan putih
    test('CTR-01 black and white contrast equals 21:1', () {
      final ratio = _contrastRatio(AppColors.black, AppColors.white);

      expect(ratio, closeTo(21.0, 0.0001));
    });

    // CTR-02: Warna yang sama harus menghasilkan ratio 1:1
    test('CTR-02 identical colors contrast equals 1:1', () {
      final ratio = _contrastRatio(AppColors.primary, AppColors.primary);

      expect(ratio, closeTo(1.0, 0.0001));
    });

    // CTR-03: Urutan warna tidak memengaruhi hasil perhitungan
    test('CTR-03 contrast calculation is symmetrical', () {
      final firstRatio = _contrastRatio(
        AppColors.primaryDark,
        AppColors.lightSurface,
      );

      final secondRatio = _contrastRatio(
        AppColors.lightSurface,
        AppColors.primaryDark,
      );

      expect(firstRatio, closeTo(secondRatio, 0.0001));
    });
  });

  group('Light Mode Contrast', () {
    // CTR-04: Memeriksa teks utama pada surface dan background
    test('CTR-04 light primary text meets WCAG AA', () {
      final backgrounds = [
        lightScheme.surface,
        lightTheme.scaffoldBackgroundColor,
        lightScheme.surfaceContainerHighest,
      ];

      for (final background in backgrounds) {
        _expectContrast(
          name: 'Light primary text',
          foreground: lightScheme.onSurface,
          background: background,
        );
      }
    });

    // CTR-05: Memeriksa hasil perbaikan warna teks sekunder
    test('CTR-05 light secondary text meets WCAG AA', () {
      final backgrounds = [
        lightScheme.surface,
        lightTheme.scaffoldBackgroundColor,
        lightScheme.surfaceContainerHighest,
      ];

      for (final background in backgrounds) {
        _expectContrast(
          name: 'Light secondary text',
          foreground: lightScheme.onSurfaceVariant,
          background: background,
        );
      }
    });

    // CTR-06: Memeriksa foreground tombol pada light mode
    test('CTR-06 light button colors meet WCAG AA', () {
      final filledStyle = lightTheme.filledButtonTheme.style!;
      final outlinedStyle = lightTheme.outlinedButtonTheme.style!;
      final textStyle = lightTheme.textButtonTheme.style!;

      _expectContrast(
        name: 'Light primary button',
        foreground: filledStyle.foregroundColor!.resolve({})!,
        background: filledStyle.backgroundColor!.resolve({})!,
      );

      _expectContrast(
        name: 'Light secondary button color pair',
        foreground: lightScheme.onSecondary,
        background: lightScheme.secondary,
      );

      _expectContrast(
        name: 'Light outlined button',
        foreground: outlinedStyle.foregroundColor!.resolve({})!,
        background: lightScheme.surface,
      );

      _expectContrast(
        name: 'Light text button',
        foreground: textStyle.foregroundColor!.resolve({})!,
        background: lightScheme.surface,
      );

      _expectContrast(
        name: 'Light danger button color pair',
        foreground: lightScheme.onError,
        background: lightScheme.error,
      );
    });

    // CTR-07: Memeriksa border input dan indikator fokus
    test('CTR-07 light input borders meet non-text contrast', () {
      final inputTheme = lightTheme.inputDecorationTheme;

      final enabledBorder = inputTheme.enabledBorder!;
      final focusedBorder = inputTheme.focusedBorder!;
      final errorBorder = inputTheme.errorBorder!;

      final backgrounds = [
        inputTheme.fillColor!,
        lightTheme.scaffoldBackgroundColor,
      ];

      for (final background in backgrounds) {
        _expectContrast(
          name: 'Light enabled input border',
          foreground: enabledBorder.borderSide.color,
          background: background,
          minimum: _nonTextContrast,
        );

        _expectContrast(
          name: 'Light focused input border',
          foreground: focusedBorder.borderSide.color,
          background: background,
          minimum: _nonTextContrast,
        );

        _expectContrast(
          name: 'Light error input border',
          foreground: errorBorder.borderSide.color,
          background: background,
          minimum: _nonTextContrast,
        );
      }
    });

    // CTR-08: Memeriksa pasangan warna semantic light mode
    test('CTR-08 light semantic containers meet WCAG AA', () {
      _expectContrast(
        name: 'Light primary container',
        foreground: lightScheme.onPrimaryContainer,
        background: lightScheme.primaryContainer,
      );

      _expectContrast(
        name: 'Light secondary container',
        foreground: lightScheme.onSecondaryContainer,
        background: lightScheme.secondaryContainer,
      );

      _expectContrast(
        name: 'Light error container',
        foreground: lightScheme.onErrorContainer,
        background: lightScheme.errorContainer,
      );
    });
  });

  group('Dark Mode Contrast', () {
    // CTR-09: Memeriksa teks utama pada dark mode
    test('CTR-09 dark primary text meets WCAG AA', () {
      final backgrounds = [
        darkScheme.surface,
        darkTheme.scaffoldBackgroundColor,
        darkScheme.surfaceContainerHighest,
      ];

      for (final background in backgrounds) {
        _expectContrast(
          name: 'Dark primary text',
          foreground: darkScheme.onSurface,
          background: background,
        );
      }
    });

    // CTR-10: Memeriksa hasil perbaikan teks sekunder dark mode
    test('CTR-10 dark secondary text meets WCAG AA', () {
      final backgrounds = [
        darkScheme.surface,
        darkTheme.scaffoldBackgroundColor,
        darkScheme.surfaceContainerHighest,
      ];

      for (final background in backgrounds) {
        _expectContrast(
          name: 'Dark secondary text',
          foreground: darkScheme.onSurfaceVariant,
          background: background,
        );
      }
    });

    // CTR-11: Memeriksa foreground tombol pada dark mode
    test('CTR-11 dark button colors meet WCAG AA', () {
      final filledStyle = darkTheme.filledButtonTheme.style!;
      final outlinedStyle = darkTheme.outlinedButtonTheme.style!;
      final textStyle = darkTheme.textButtonTheme.style!;

      _expectContrast(
        name: 'Dark primary button',
        foreground: filledStyle.foregroundColor!.resolve({})!,
        background: filledStyle.backgroundColor!.resolve({})!,
      );

      _expectContrast(
        name: 'Dark secondary button color pair',
        foreground: darkScheme.onSecondary,
        background: darkScheme.secondary,
      );

      _expectContrast(
        name: 'Dark outlined button',
        foreground: outlinedStyle.foregroundColor!.resolve({})!,
        background: darkScheme.surface,
      );

      _expectContrast(
        name: 'Dark text button',
        foreground: textStyle.foregroundColor!.resolve({})!,
        background: darkScheme.surface,
      );

      _expectContrast(
        name: 'Dark danger button color pair',
        foreground: darkScheme.onError,
        background: darkScheme.error,
      );
    });

    // CTR-12: Memeriksa border input dan indikator fokus dark mode
    test('CTR-12 dark input borders meet non-text contrast', () {
      final inputTheme = darkTheme.inputDecorationTheme;

      final enabledBorder = inputTheme.enabledBorder!;
      final focusedBorder = inputTheme.focusedBorder!;
      final errorBorder = inputTheme.errorBorder!;

      final backgrounds = [
        inputTheme.fillColor!,
        darkTheme.scaffoldBackgroundColor,
      ];

      for (final background in backgrounds) {
        _expectContrast(
          name: 'Dark enabled input border',
          foreground: enabledBorder.borderSide.color,
          background: background,
          minimum: _nonTextContrast,
        );

        _expectContrast(
          name: 'Dark focused input border',
          foreground: focusedBorder.borderSide.color,
          background: background,
          minimum: _nonTextContrast,
        );

        _expectContrast(
          name: 'Dark error input border',
          foreground: errorBorder.borderSide.color,
          background: background,
          minimum: _nonTextContrast,
        );
      }
    });

    // CTR-13: Memeriksa pasangan warna semantic dark mode
    test('CTR-13 dark semantic containers meet WCAG AA', () {
      _expectContrast(
        name: 'Dark primary container',
        foreground: darkScheme.onPrimaryContainer,
        background: darkScheme.primaryContainer,
      );

      _expectContrast(
        name: 'Dark secondary container',
        foreground: darkScheme.onSecondaryContainer,
        background: darkScheme.secondaryContainer,
      );

      _expectContrast(
        name: 'Dark error container',
        foreground: darkScheme.onErrorContainer,
        background: darkScheme.errorContainer,
      );
    });
  });

  group('Financial and Semantic Contrast', () {
    // CTR-14: Memeriksa warna foreground BentoCard light mode
    test('CTR-14 light BentoCard color pairs meet WCAG AA', () {
      _expectContrast(
        name: 'Light income card',
        foreground: const Color(0xFF14532D),
        background: AppColors.lightIncomeCard,
      );

      _expectContrast(
        name: 'Light expense card',
        foreground: const Color(0xFF4C1D95),
        background: AppColors.lightExpenseCard,
      );

      _expectContrast(
        name: 'Light tip card',
        foreground: const Color(0xFF115E59),
        background: AppColors.lightTipCard,
      );

      _expectContrast(
        name: 'Light service card',
        foreground: const Color(0xFF92400E),
        background: AppColors.lightServiceCard,
      );

      _expectContrast(
        name: 'Light neutral card',
        foreground: lightScheme.onSurfaceVariant,
        background: lightScheme.surface,
      );
    });

    // CTR-15: Memeriksa warna foreground BentoCard dark mode
    test('CTR-15 dark BentoCard color pairs meet WCAG AA', () {
      _expectContrast(
        name: 'Dark income card',
        foreground: const Color(0xFFBBF7D0),
        background: AppColors.darkIncomeCard,
      );

      _expectContrast(
        name: 'Dark expense card',
        foreground: const Color(0xFFDDD6FE),
        background: AppColors.darkExpenseCard,
      );

      _expectContrast(
        name: 'Dark tip card',
        foreground: const Color(0xFF99F6E4),
        background: AppColors.darkTipCard,
      );

      _expectContrast(
        name: 'Dark service card',
        foreground: const Color(0xFFFDE68A),
        background: AppColors.darkServiceCard,
      );

      _expectContrast(
        name: 'Dark neutral card',
        foreground: darkScheme.onSurfaceVariant,
        background: darkScheme.surface,
      );
    });

    // CTR-16: Memeriksa status success dan informasi pendapatan
    test('CTR-16 success and income status meet WCAG AA', () {
      _expectContrast(
        name: 'Light success status',
        foreground: AppColors.primaryDark,
        background: AppColors.successContainer,
      );

      _expectContrast(
        name: 'Dark success status',
        foreground: AppColors.primaryLight,
        background: AppColors.darkIncomeCard,
      );

      _expectContrast(
        name: 'Light income secondary text',
        foreground: lightScheme.onSurfaceVariant,
        background: AppColors.lightIncomeCard,
      );

      _expectContrast(
        name: 'Dark income secondary text',
        foreground: darkScheme.onSurfaceVariant,
        background: AppColors.darkIncomeCard,
      );
    });

    // CTR-17: Memeriksa status warning dan neutral
    test('CTR-17 warning and neutral status meet WCAG AA', () {
      _expectContrast(
        name: 'Light warning status',
        foreground: const Color(0xFFB45309),
        background: lightScheme.surfaceContainerHighest,
      );

      _expectContrast(
        name: 'Dark warning status',
        foreground: const Color(0xFFFCD34D),
        background: darkScheme.surfaceContainerHighest,
      );

      _expectContrast(
        name: 'Light neutral status',
        foreground: lightScheme.onSurfaceVariant,
        background: lightScheme.surfaceContainerHighest,
      );

      _expectContrast(
        name: 'Dark neutral status',
        foreground: darkScheme.onSurfaceVariant,
        background: darkScheme.surfaceContainerHighest,
      );
    });
  });

  group('Card Detail and Brand Contrast', () {
    // CTR-18: Memeriksa accent text dan ikon modal detail
    test('CTR-18 card detail color pairs meet WCAG AA', () {
      final lightAccents = <String, Color>{
        'Income': AppColors.primaryDark,
        'Expense': AppColors.secondaryDark,
        'Tip': const Color(0xFF0F766E),
        'Service': const Color(0xFFB45309),
      };

      final darkAccents = <String, Color>{
        'Income': AppColors.primaryLight,
        'Expense': AppColors.secondary,
        'Tip': const Color(0xFF5EEAD4),
        'Service': const Color(0xFFFCD34D),
      };

      for (final entry in lightAccents.entries) {
        _expectContrast(
          name: 'Light ${entry.key} detail text',
          foreground: entry.value,
          background: lightScheme.surface,
        );

        _expectContrast(
          name: 'Light ${entry.key} detail icon',
          foreground: entry.value,
          background: _blendBackground(
            foreground: entry.value,
            background: lightScheme.surface,
          ),
          minimum: _nonTextContrast,
        );
      }

      for (final entry in darkAccents.entries) {
        _expectContrast(
          name: 'Dark ${entry.key} detail text',
          foreground: entry.value,
          background: darkScheme.surface,
        );

        _expectContrast(
          name: 'Dark ${entry.key} detail icon',
          foreground: entry.value,
          background: _blendBackground(
            foreground: entry.value,
            background: darkScheme.surface,
          ),
          minimum: _nonTextContrast,
        );
      }
    });

    // CTR-19: Memeriksa foreground sepanjang balance gradient
    test('CTR-19 balance gradient foreground meets WCAG AA', () {
      final gradientColors = AppColors.balanceGradient.colors;

      for (var index = 0; index < gradientColors.length - 1; index++) {
        for (var step = 0; step <= 100; step++) {
          final background = Color.lerp(
            gradientColors[index],
            gradientColors[index + 1],
            step / 100,
          )!;

          _expectContrast(
            name: 'Balance gradient brand title',
            foreground: AppColors.white,
            background: background,
            minimum: _largeTextContrast,
          );

          _expectContrast(
            name: 'Balance gradient white text',
            foreground: AppColors.white,
            background: background,
          );

          _expectContrast(
            name: 'Balance gradient tagline',
            foreground: AppColors.primaryLight,
            background: background,
          );

          _expectContrast(
            name: 'Balance gradient subtitle',
            foreground: const Color(0xFFBBF7D0),
            background: background,
          );
        }
      }
    });

    // CTR-20: Memastikan identitas warna RIDEON tetap konsisten
    test('CTR-20 brand colors remain consistent', () {
      expect(AppColors.primary, const Color(0xFF22C55E));

      expect(AppColors.secondary, const Color(0xFFC4B5FD));

      expect(lightScheme.primary, AppColors.primary);
      expect(darkScheme.primary, AppColors.primary);

      expect(lightScheme.secondary, AppColors.secondary);
      expect(darkScheme.secondary, AppColors.secondary);

      expect(AppColors.brandGradient.colors, [
        AppColors.primary,
        AppColors.secondary,
      ]);
    });
  });
}
