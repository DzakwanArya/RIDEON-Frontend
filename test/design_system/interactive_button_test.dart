import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rideon/shared/widgets/app_button.dart';

import 'design_system_test_helper.dart';

void main() {
  group('Interactive AppButton', () {
    // Memastikan tombol simulasi tersedia
    testWidgets('BTN-01: menampilkan tombol simpan pendapatan', (tester) async {
      await pumpDesignSystemPage(tester);

      final button = find.text('Simpan Pendapatan');

      await scrollToPreview(tester, button);

      expect(button, findsOneWidget);
      expect(tester.takeException(), isNull);

      await disposePreview(tester);
    });

    // Memastikan loading selesai setelah dua detik
    testWidgets('BTN-02: loading berubah menjadi ready', (tester) async {
      await pumpDesignSystemPage(tester);

      await tapPreview(tester, find.text('Simpan Pendapatan'));

      expect(find.text('Menyimpan...'), findsOneWidget);
      expect(find.text('Status: Processing'), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));

      expect(find.text('Simpan Pendapatan'), findsOneWidget);

      expect(find.text('Status: Ready'), findsWidgets);

      expect(find.text('Simulasi penyimpanan berhasil!'), findsOneWidget);

      expect(tester.takeException(), isNull);

      await disposePreview(tester);
    });

    // Memastikan tombol tidak dapat ditekan selama loading
    testWidgets('BTN-03: mencegah duplicate submission', (tester) async {
      await pumpDesignSystemPage(tester);

      await tapPreview(tester, find.text('Simpan Pendapatan'));

      final loadingButton = find.ancestor(
        of: find.text('Menyimpan...'),
        matching: find.byType(AppButton),
      );

      final appButton = tester.widget<AppButton>(loadingButton);

      expect(appButton.isLoading, isTrue);

      final filledButton = find.descendant(
        of: loadingButton,
        matching: find.byType(FilledButton),
      );

      expect(tester.widget<FilledButton>(filledButton).onPressed, isNull);

      await tester.pump(const Duration(seconds: 2));

      expect(find.text('Simpan Pendapatan'), findsOneWidget);

      expect(tester.takeException(), isNull);

      await disposePreview(tester);
    });
  });
}
