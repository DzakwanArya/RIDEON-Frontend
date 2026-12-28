import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_elevation.dart';
import 'app_radius.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Konfigurasi tema utama aplikasi RIDEON.
class AppTheme {
  AppTheme._();

  // Tema terang dan gelap aplikasi
  static final ThemeData lightTheme = _buildTheme(isDark: false);
  static final ThemeData darkTheme = _buildTheme(isDark: true);

  // Membuat skema warna berdasarkan mode aplikasi
  static ColorScheme _buildColorScheme({required bool isDark}) {
    return ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: isDark ? Brightness.dark : Brightness.light,
    ).copyWith(
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      primaryContainer: isDark
          ? AppColors.darkIncomeCard
          : AppColors.primaryContainer,
      onPrimaryContainer: isDark
          ? AppColors.primaryLight
          : AppColors.primaryDark,

      secondary: AppColors.secondary,
      onSecondary: AppColors.onSecondary,
      secondaryContainer: isDark
          ? AppColors.darkExpenseCard
          : AppColors.secondaryContainer,
      onSecondaryContainer: isDark
          ? AppColors.secondaryLight
          : AppColors.secondaryDark,

      surface: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      onSurface: isDark
          ? AppColors.darkTextPrimary
          : AppColors.lightTextPrimary,
      onSurfaceVariant: isDark
          ? AppColors.darkTextSecondary
          : AppColors.lightTextSecondary,

      surfaceContainerHighest: isDark
          ? AppColors.darkSurfaceVariant
          : AppColors.lightSurfaceVariant,

      outline: isDark
          ? AppColors.darkTextSecondary
          : AppColors.lightTextSecondary,
      outlineVariant: isDark ? AppColors.darkBorder : AppColors.lightBorder,

      error: isDark ? const Color(0xFFFCA5A5) : AppColors.error,
      onError: isDark ? const Color(0xFF450A0A) : AppColors.white,
      errorContainer: isDark
          ? const Color(0xFF450A0A)
          : AppColors.errorContainer,
      onErrorContainer: isDark
          ? const Color(0xFFFECACA)
          : const Color(0xFF991B1B),

      shadow: AppColors.black,
    );
  }

  // Menggabungkan seluruh konfigurasi Design System
  static ThemeData _buildTheme({required bool isDark}) {
    final colorScheme = _buildColorScheme(isDark: isDark);

    final textTheme = AppTypography.textTheme(isDark: isDark);

    final background = isDark
        ? AppColors.darkBackground
        : AppColors.lightBackground;

    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;

    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;

    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    final accentColor = isDark ? AppColors.primaryLight : AppColors.primaryDark;

    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,

      // Konfigurasi font dan warna dasar
      fontFamily: AppTypography.fontFamily,
      textTheme: textTheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      disabledColor: isDark ? AppColors.darkDisabled : AppColors.lightDisabled,

      // Konfigurasi AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: textPrimary,
        elevation: AppElevation.appBar,
        scrolledUnderElevation: AppElevation.level0,
        surfaceTintColor: AppColors.transparent,
        centerTitle: true,
        titleTextStyle: textTheme.titleLarge,
        iconTheme: IconThemeData(color: textPrimary, size: 24),
      ),

      // Konfigurasi ikon
      iconTheme: IconThemeData(color: textPrimary, size: 24),

      // Konfigurasi kartu
      cardTheme: CardThemeData(
        color: surface,
        elevation: AppElevation.card,
        surfaceTintColor: AppColors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.cardRadius,
          side: BorderSide(color: borderColor),
        ),
      ),

      // Konfigurasi Filled Button
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          disabledBackgroundColor: isDark
              ? AppColors.darkDisabled
              : AppColors.lightDisabled,
          disabledForegroundColor: textSecondary,
          elevation: AppElevation.button,
          minimumSize: const Size(0, 52),
          padding: AppSpacing.buttonInsets,
          textStyle: AppTypography.button(),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.buttonRadius,
          ),
        ),
      ),

      // Konfigurasi Elevated Button
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          elevation: AppElevation.button,
          minimumSize: const Size(0, 52),
          padding: AppSpacing.buttonInsets,
          textStyle: AppTypography.button(),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.buttonRadius,
          ),
        ),
      ),

      // Konfigurasi Outlined Button
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: accentColor,
          minimumSize: const Size(0, 52),
          padding: AppSpacing.buttonInsets,
          textStyle: AppTypography.button(color: accentColor),
          side: BorderSide(color: accentColor),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.buttonRadius,
          ),
        ),
      ),

      // Konfigurasi Text Button
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accentColor,
          minimumSize: const Size(0, 48),
          textStyle: AppTypography.button(color: accentColor),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.buttonRadius,
          ),
        ),
      ),

      // Konfigurasi input dan form
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: AppSpacing.inputInsets,
        hintStyle: textTheme.bodyMedium?.copyWith(color: textSecondary),
        labelStyle: textTheme.bodyMedium?.copyWith(color: textSecondary),
        floatingLabelStyle: TextStyle(
          color: accentColor,
          fontWeight: FontWeight.w600,
        ),
        prefixIconColor: textSecondary,
        suffixIconColor: textSecondary,
        border: OutlineInputBorder(
          borderRadius: AppRadius.inputRadius,
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.inputRadius,
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.inputRadius,
          borderSide: BorderSide(color: accentColor, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.inputRadius,
          borderSide: BorderSide(color: colorScheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.inputRadius,
          borderSide: BorderSide(color: colorScheme.error, width: 1.5),
        ),
      ),

      // Konfigurasi Navigation Bar
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        elevation: AppElevation.navigationBar,
        surfaceTintColor: AppColors.transparent,
        height: 72,
        indicatorColor: isDark
            ? AppColors.darkIncomeCard
            : AppColors.primaryContainer,
        indicatorShape: const RoundedRectangleBorder(
          borderRadius: AppRadius.radiusLG,
        ),
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((states) {
          final isSelected = states.contains(WidgetState.selected);

          return TextStyle(
            fontFamily: AppTypography.fontFamily,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? accentColor : textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData>((states) {
          final isSelected = states.contains(WidgetState.selected);

          return IconThemeData(
            color: isSelected ? accentColor : textSecondary,
            size: 24,
          );
        }),
      ),

      // Konfigurasi Floating Action Button
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        elevation: AppElevation.floatingActionButton,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.radiusLG),
      ),

      // Konfigurasi dialog
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        elevation: AppElevation.dialog,
        surfaceTintColor: AppColors.transparent,
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.dialogRadius,
        ),
      ),

      // Konfigurasi Bottom Sheet
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        modalBackgroundColor: surface,
        elevation: AppElevation.bottomSheet,
        modalElevation: AppElevation.bottomSheet,
        surfaceTintColor: AppColors.transparent,
        dragHandleColor: textSecondary,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.bottomSheetRadius,
        ),
      ),

      // Konfigurasi Chip
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        selectedColor: isDark
            ? AppColors.darkIncomeCard
            : AppColors.primaryContainer,
        labelStyle: textTheme.labelMedium,
        secondaryLabelStyle: textTheme.labelMedium,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        side: BorderSide(color: borderColor),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.chipRadius),
      ),

      // Konfigurasi SnackBar
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark
            ? AppColors.lightSurface
            : AppColors.darkSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: isDark
              ? AppColors.lightTextPrimary
              : AppColors.darkTextPrimary,
        ),
        actionTextColor: isDark
            ? AppColors.primaryDark
            : AppColors.primaryLight,
        behavior: SnackBarBehavior.floating,
        elevation: AppElevation.level2,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusMD),
      ),

      // Konfigurasi garis pemisah
      dividerTheme: DividerThemeData(
        color: borderColor,
        thickness: 1,
        space: 1,
      ),

      // Konfigurasi Switch
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.disabled)) {
            return null;
          }

          if (states.contains(WidgetState.selected)) {
            return AppColors.onPrimary;
          }

          return null;
        }),
        trackColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.disabled)) {
            return null;
          }

          if (states.contains(WidgetState.selected)) {
            return AppColors.primary;
          }

          return null;
        }),
      ),

      // Konfigurasi indikator loading
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: accentColor,
        linearTrackColor: borderColor,
      ),

      // Konfigurasi ListTile
      listTileTheme: ListTileThemeData(
        iconColor: textSecondary,
        textColor: textPrimary,
        contentPadding: AppSpacing.cardInsets,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.cardRadius),
      ),
    );
  }
}
