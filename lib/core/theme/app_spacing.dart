import 'package:flutter/material.dart';

/// Standar jarak antar komponen RIDEON.
class AppSpacing {
  AppSpacing._();

  // Ukuran spacing dasar
  static const double none = 0;
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
  static const double huge = 64;

  // Jarak berdasarkan kebutuhan komponen
  static const double pagePadding = 20;
  static const double cardPadding = 16;
  static const double sectionSpacing = 24;
  static const double itemSpacing = 12;
  static const double gridSpacing = 12;
  static const double iconSpacing = 8;
  static const double buttonSpacing = 12;

  // Padding halaman dan komponen
  static const EdgeInsets pageInsets = EdgeInsets.all(pagePadding);

  static const EdgeInsets cardInsets = EdgeInsets.all(cardPadding);

  static const EdgeInsets horizontalInsets = EdgeInsets.symmetric(
    horizontal: pagePadding,
  );

  static const EdgeInsets verticalInsets = EdgeInsets.symmetric(vertical: lg);

  static const EdgeInsets buttonInsets = EdgeInsets.symmetric(
    horizontal: xl,
    vertical: lg,
  );

  static const EdgeInsets inputInsets = EdgeInsets.symmetric(
    horizontal: lg,
    vertical: lg,
  );

  // Widget jarak vertikal
  static const SizedBox verticalXS = SizedBox(height: xs);
  static const SizedBox verticalSM = SizedBox(height: sm);
  static const SizedBox verticalMD = SizedBox(height: md);
  static const SizedBox verticalLG = SizedBox(height: lg);
  static const SizedBox verticalXL = SizedBox(height: xl);
  static const SizedBox verticalXXL = SizedBox(height: xxl);
  static const SizedBox verticalXXXL = SizedBox(height: xxxl);

  // Widget jarak horizontal
  static const SizedBox horizontalXS = SizedBox(width: xs);
  static const SizedBox horizontalSM = SizedBox(width: sm);
  static const SizedBox horizontalMD = SizedBox(width: md);
  static const SizedBox horizontalLG = SizedBox(width: lg);
  static const SizedBox horizontalXL = SizedBox(width: xl);
  static const SizedBox horizontalXXL = SizedBox(width: xxl);
}
