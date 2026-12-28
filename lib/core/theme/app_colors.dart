import 'package:flutter/material.dart';

/// Konfigurasi warna utama Design System RIDEON.
class AppColors {
  AppColors._();

  // Brand colors
  static const Color primary = Color(0xFF22C55E);
  static const Color primaryLight = Color(0xFF86EFAC);
  static const Color primaryDark = Color(0xFF15803D);
  static const Color primaryContainer = Color(0xFFDCFCE7);

  static const Color secondary = Color(0xFFC4B5FD);
  static const Color secondaryLight = Color(0xFFEDE9FE);
  static const Color secondaryDark = Color(0xFF7C3AED);
  static const Color secondaryContainer = Color(0xFFEDE9FE);

  // Semantic colors
  static const Color success = Color(0xFF16A34A);
  static const Color error = Color(0xFFDC2626);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF2563EB);

  // Semantic container colors
  static const Color successContainer = Color(0xFFDCFCE7);
  static const Color errorContainer = Color(0xFFFEE2E2);
  static const Color warningContainer = Color(0xFFFEF3C7);
  static const Color infoContainer = Color(0xFFDBEAFE);

  // Warna fitur keuangan
  static const Color income = Color(0xFF22C55E);
  static const Color expense = Color(0xFF7C3AED);
  static const Color tip = Color(0xFF0D9488);
  static const Color netIncome = Color(0xFF15803D);

  // Warna status perawatan kendaraan
  static const Color service = Color(0xFFF59E0B);
  static const Color serviceUpcoming = Color(0xFFF59E0B);
  static const Color serviceOverdue = Color(0xFFDC2626);
  static const Color serviceCompleted = Color(0xFF16A34A);

  // Light mode
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFF1F5F9);
  static const Color lightTextPrimary = Color(0xFF111827);

  // Meningkatkan kontras teks sekunder pada light mode
  static const Color lightTextSecondary = Color(0xFF475569);

  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightDivider = Color(0xFFE2E8F0);
  static const Color lightDisabled = Color(0xFFCBD5E1);

  // Dark mode
  static const Color darkBackground = Color(0xFF111827);
  static const Color darkSurface = Color(0xFF1F2937);
  static const Color darkSurfaceVariant = Color(0xFF374151);
  static const Color darkTextPrimary = Color(0xFFF9FAFB);

  // Meningkatkan kontras teks sekunder pada dark mode
  static const Color darkTextSecondary = Color(0xFFD1D5DB);

  static const Color darkBorder = Color(0xFF374151);
  static const Color darkDivider = Color(0xFF374151);
  static const Color darkDisabled = Color(0xFF4B5563);

  // Warna Bento Card pada light mode
  static const Color lightIncomeCard = Color(0xFFDCFCE7);
  static const Color lightExpenseCard = Color(0xFFEDE9FE);
  static const Color lightTipCard = Color(0xFFCCFBF1);
  static const Color lightServiceCard = Color(0xFFFEF3C7);

  // Warna Bento Card pada dark mode
  static const Color darkIncomeCard = Color(0xFF153B2B);
  static const Color darkExpenseCard = Color(0xFF352650);
  static const Color darkTipCard = Color(0xFF134E4A);
  static const Color darkServiceCard = Color(0xFF422006);

  // Warna teks pada komponen berwarna
  static const Color onPrimary = Color(0xFF111827);
  static const Color onSecondary = Color(0xFF111827);
  static const Color onPrimaryDark = Color(0xFFFFFFFF);

  // Warna dasar
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Colors.transparent;

  // Gradient untuk kartu ringkasan keuangan
  static const LinearGradient balanceGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF14532D), Color(0xFF166534)],
  );

  // Gradient identitas visual RIDEON
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, secondary],
  );
}
