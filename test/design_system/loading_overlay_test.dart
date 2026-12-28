import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rideon/shared/widgets/app_loading.dart';

import 'design_system_test_helper.dart';

// Memulai simulasi loading overlay
Future<void> startLoadingOverlay(WidgetTester tester) async {
  await tapPreview(tester, find.text('Simulasi Loading Overlay'));
}

// Menyelesaikan timer loading overlay
Future<void> completeLoadingOverlay(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 3));

  await finishPreviewAnimation(tester);
}

// Mengambil widget loading overlay
AppLoadingOverlay getLoadingOverlay(WidgetTester tester) {
  return tester.widget<AppLoadingOverlay>(find.byType(AppLoadingOverlay));
}

void main() {
  group('Loading Overlay', () {
    // Memastikan overlay muncul ketika loading
    testWidgets('OVERLAY-01: menampilkan loading overlay', (tester) async {
      await pumpDesignSystemPage(tester);

      expect(getLoadingOverlay(tester).isLoading, isFalse);

      await startLoadingOverlay(tester);

      expect(getLoadingOverlay(tester).isLoading, isTrue);

      expect(find.text('Menyimpan data...'), findsOneWidget);

      await completeLoadingOverlay(tester);

      expect(tester.takeException(), isNull);

      await disposePreview(tester);
    });

    // Memastikan overlay memblokir interaksi halaman
    testWidgets('OVERLAY-02: memblokir interaksi selama loading', (
      tester,
    ) async {
      await pumpDesignSystemPage(tester);

      await startLoadingOverlay(tester);

      final overlay = find.byType(AppLoadingOverlay);

      final barrier = find.descendant(
        of: overlay,
        matching: find.byType(ModalBarrier),
      );

      expect(barrier, findsOneWidget);

      expect(tester.widget<ModalBarrier>(barrier).dismissible, isFalse);

      final absorber = find.descendant(
        of: overlay,
        matching: find.byWidgetPredicate(
          (widget) => widget is AbsorbPointer && widget.absorbing,
        ),
      );

      expect(absorber, findsWidgets);

      final popScope = find.byWidgetPredicate(
        (widget) => widget is PopScope && !widget.canPop,
      );

      expect(popScope, findsWidgets);

      final themeMenu = tester.widget<PopupMenuButton<ThemeMode>>(
        find.byType(PopupMenuButton<ThemeMode>),
      );

      expect(themeMenu.enabled, isFalse);

      await completeLoadingOverlay(tester);

      expect(tester.takeException(), isNull);

      await disposePreview(tester);
    });

    // Memastikan loading selesai dan counter bertambah
    testWidgets('OVERLAY-03: menyelesaikan loading overlay', (tester) async {
      await pumpDesignSystemPage(tester);

      await startLoadingOverlay(tester);

      await completeLoadingOverlay(tester);

      expect(getLoadingOverlay(tester).isLoading, isFalse);

      expect(find.text('Simulasi berhasil: 1 kali'), findsOneWidget);

      expect(find.text('Simulasi penyimpanan berhasil!'), findsOneWidget);

      expect(tester.takeException(), isNull);

      await disposePreview(tester);
    });

    // Memastikan reset mengembalikan counter ke nol
    testWidgets('OVERLAY-04: mereset simulasi loading overlay', (tester) async {
      await pumpDesignSystemPage(tester);

      await startLoadingOverlay(tester);
      await completeLoadingOverlay(tester);

      await startLoadingOverlay(tester);
      await completeLoadingOverlay(tester);

      expect(find.text('Simulasi berhasil: 2 kali'), findsOneWidget);

      await tapPreview(tester, find.text('Reset Simulasi'));

      expect(find.text('Simulasi berhasil: 0 kali'), findsOneWidget);

      expect(getLoadingOverlay(tester).isLoading, isFalse);

      expect(tester.takeException(), isNull);

      await disposePreview(tester);
    });
  });
}
