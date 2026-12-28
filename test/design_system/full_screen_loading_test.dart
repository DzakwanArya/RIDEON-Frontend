import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rideon/dev/design_system/pages/design_system_page.dart';
import 'package:rideon/dev/design_system/pages/full_screen_loading_preview_page.dart';
import 'package:rideon/shared/widgets/app_loading.dart';

import 'design_system_test_helper.dart';

// Membuka halaman simulasi full screen loading
Future<void> openFullScreenLoading(WidgetTester tester) async {
  await tapPreview(tester, find.text('Simulasi Full Screen Loading'));

  await finishPreviewAnimation(tester);
}

void main() {
  group('Full Screen Loading', () {
    // Memastikan halaman loading dapat dibuka
    testWidgets('FULL-01: membuka full screen loading', (tester) async {
      await pumpDesignSystemPage(tester);

      await openFullScreenLoading(tester);

      expect(find.byType(FullScreenLoadingPreviewPage), findsOneWidget);

      expect(find.byType(AppFullScreenLoading), findsOneWidget);

      expect(find.text('RIDEON'), findsWidgets);

      await tester.pump(const Duration(seconds: 3));

      await finishPreviewAnimation(tester);
      await disposePreview(tester);
    });

    // Memastikan loading selesai secara otomatis
    testWidgets('FULL-02: kembali otomatis setelah loading', (tester) async {
      await pumpDesignSystemPage(tester);

      await openFullScreenLoading(tester);

      await tester.pump(const Duration(seconds: 3));

      await finishPreviewAnimation(tester);

      expect(find.byType(FullScreenLoadingPreviewPage), findsNothing);

      expect(find.byType(DesignSystemPage), findsOneWidget);

      expect(find.text('Status: Loading selesai'), findsOneWidget);

      expect(tester.takeException(), isNull);

      await disposePreview(tester);
    });

    // Memastikan timer aman setelah loading dibatalkan
    testWidgets('FULL-03: membatalkan loading tanpa runtime error', (
      tester,
    ) async {
      await pumpDesignSystemPage(tester);

      await openFullScreenLoading(tester);

      final loadingPage = find.byType(FullScreenLoadingPreviewPage);

      // Membatalkan halaman melalui Navigator
      Navigator.of(tester.element(loadingPage)).pop(false);

      await finishPreviewAnimation(tester);

      expect(loadingPage, findsNothing);

      expect(find.text('Status: Loading dibatalkan'), findsOneWidget);

      // Melewati durasi timer awal
      await tester.pump(const Duration(seconds: 5));

      expect(find.byType(DesignSystemPage), findsOneWidget);

      expect(tester.takeException(), isNull);

      await disposePreview(tester);
    });
  });
}
