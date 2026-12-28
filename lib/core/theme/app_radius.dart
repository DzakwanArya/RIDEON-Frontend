import 'package:flutter/material.dart';

/// Standar sudut komponen Design System RIDEON.
class AppRadius {
  AppRadius._();

  // Ukuran radius dasar
  static const double none = 0;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double full = 999;

  // Radius berdasarkan jenis komponen
  static const double button = 16;
  static const double input = 16;
  static const double card = 16;
  static const double bentoCard = 24;
  static const double dialog = 24;
  static const double bottomSheet = 28;
  static const double chip = 12;
  static const double avatar = full;

  // Border radius siap digunakan
  static const BorderRadius radiusXS = BorderRadius.all(Radius.circular(xs));

  static const BorderRadius radiusSM = BorderRadius.all(Radius.circular(sm));

  static const BorderRadius radiusMD = BorderRadius.all(Radius.circular(md));

  static const BorderRadius radiusLG = BorderRadius.all(Radius.circular(lg));

  static const BorderRadius radiusXL = BorderRadius.all(Radius.circular(xl));

  static const BorderRadius radiusXXL = BorderRadius.all(Radius.circular(xxl));

  static const BorderRadius radiusFull = BorderRadius.all(
    Radius.circular(full),
  );

  // Border radius khusus komponen
  static const BorderRadius buttonRadius = BorderRadius.all(
    Radius.circular(button),
  );

  static const BorderRadius inputRadius = BorderRadius.all(
    Radius.circular(input),
  );

  static const BorderRadius cardRadius = BorderRadius.all(
    Radius.circular(card),
  );

  static const BorderRadius bentoRadius = BorderRadius.all(
    Radius.circular(bentoCard),
  );

  static const BorderRadius dialogRadius = BorderRadius.all(
    Radius.circular(dialog),
  );

  static const BorderRadius chipRadius = BorderRadius.all(
    Radius.circular(chip),
  );

  // Radius bagian atas modal bottom sheet
  static const BorderRadius bottomSheetRadius = BorderRadius.only(
    topLeft: Radius.circular(bottomSheet),
    topRight: Radius.circular(bottomSheet),
  );
}
