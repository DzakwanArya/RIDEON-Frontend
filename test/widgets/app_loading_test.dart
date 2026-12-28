import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rideon/shared/widgets/app_loading.dart';

import 'test_helper.dart';

void main() {
  group('AppLoading', () {
    // Menguji indikator circular
    testWidgets('Menampilkan circular loading', (tester) async {
      await pumpTestWidget(tester, const AppLoading());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      expect(find.text('Memuat data...'), findsOneWidget);
    });

    // Menguji indikator linear
    testWidgets('Menampilkan linear loading', (tester) async {
      await pumpTestWidget(
        tester,
        const AppLoading(variant: AppLoadingVariant.linear),
      );

      expect(find.byType(LinearProgressIndicator), findsOneWidget);
    });

    // Menguji nilai progress loading
    testWidgets('Mendukung determinate progress', (tester) async {
      await pumpTestWidget(
        tester,
        const AppLoading(variant: AppLoadingVariant.linear, value: 0.65),
      );

      final indicator = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );

      expect(indicator.value, 0.65);
    });

    // Menguji loading tanpa pesan
    testWidgets('Mendukung loading tanpa teks', (tester) async {
      await pumpTestWidget(tester, const AppLoading(message: null));

      expect(find.text('Memuat data...'), findsNothing);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    // Menguji full screen loading
    testWidgets('Menampilkan full screen loading dan brand', (tester) async {
      await pumpTestWidget(
        tester,
        const SizedBox.expand(
          child: AppFullScreenLoading(
            showBrand: true,
            message: 'Memuat Dashboard...',
          ),
        ),
      );

      expect(find.text('RIDEON'), findsOneWidget);
      expect(find.text('Memuat Dashboard...'), findsOneWidget);
    });

    // Menguji overlay memblokir dan memulihkan interaksi
    testWidgets('Overlay memblokir interaksi ketika loading', (tester) async {
      int tapCount = 0;

      final button = ElevatedButton(
        onPressed: () => tapCount++,
        child: const Text('Simpan'),
      );

      // Mencari ModalBarrier khusus milik AppLoadingOverlay
      final barrierFinder = find.descendant(
        of: find.byType(AppLoadingOverlay),
        matching: find.byType(ModalBarrier),
      );

      // Mengaktifkan loading overlay
      await pumpTestWidget(
        tester,
        AppLoadingOverlay(
          isLoading: true,
          child: SizedBox(
            width: 350,
            height: 400,
            child: Center(child: button),
          ),
        ),
      );

      expect(barrierFinder, findsOneWidget);
      expect(find.text('Memproses...'), findsOneWidget);

      // Memastikan tombol tidak dapat ditekan saat loading
      await tester.tap(find.text('Simpan'), warnIfMissed: false);

      await tester.pump();

      expect(tapCount, 0);

      // Menonaktifkan loading overlay
      await pumpTestWidget(
        tester,
        AppLoadingOverlay(
          isLoading: false,
          child: SizedBox(
            width: 350,
            height: 400,
            child: Center(child: button),
          ),
        ),
      );

      expect(barrierFinder, findsNothing);
      expect(find.text('Memproses...'), findsNothing);

      // Memastikan tombol kembali dapat digunakan
      await tester.tap(find.text('Simpan'));
      await tester.pump();

      expect(tapCount, 1);
    });
  });
}
