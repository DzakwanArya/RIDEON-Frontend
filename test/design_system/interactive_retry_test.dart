import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rideon/dev/design_system/widgets/interactive_retry_preview.dart';
import 'package:rideon/shared/widgets/app_button.dart';
import 'package:rideon/shared/widgets/app_error_state.dart';
import 'package:rideon/shared/widgets/app_loading.dart';

import 'design_system_test_helper.dart';

// Memulai proses retry
Future<void> startRetry(WidgetTester tester) async {
  await tapPreview(tester, find.text('Coba Lagi'));

  await finishPreviewAnimation(tester);
}

// Menyelesaikan proses retry
Future<void> completeRetry(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 3));

  await finishPreviewAnimation(tester);
}

void main() {
  group('Interactive Retry Simulation', () {
    // Memastikan kondisi awal adalah error
    testWidgets('RETRY-01: menampilkan kondisi error awal', (tester) async {
      await pumpPreviewWidget(tester, const InteractiveRetryPreview());

      expect(find.byType(AppErrorState), findsOneWidget);

      expect(find.text('Koneksi bermasalah'), findsOneWidget);

      expect(find.text('Status: Error'), findsOneWidget);

      expect(find.text('Jumlah percobaan: 0 kali'), findsOneWidget);

      expect(tester.takeException(), isNull);
    });

    // Memastikan error berubah menjadi retry loading
    testWidgets('RETRY-02: menampilkan retry loading', (tester) async {
      await pumpPreviewWidget(tester, const InteractiveRetryPreview());

      await startRetry(tester);

      expect(find.byType(AppLoading), findsOneWidget);

      expect(find.text('Menghubungkan kembali...'), findsOneWidget);

      expect(find.text('Status: Retrying'), findsOneWidget);

      expect(find.text('Jumlah percobaan: 1 kali'), findsOneWidget);

      await completeRetry(tester);

      expect(tester.takeException(), isNull);
    });

    // Memastikan retry dan reset diblokir saat loading
    testWidgets('RETRY-03: mencegah duplicate retry', (tester) async {
      await pumpPreviewWidget(tester, const InteractiveRetryPreview());

      // Menyimpan callback untuk menguji state guard
      final errorState = tester.widget<AppErrorState>(
        find.byType(AppErrorState),
      );

      final retryCallback = errorState.onRetry!;

      retryCallback();
      retryCallback();
      retryCallback();

      await tester.pump();
      await finishPreviewAnimation(tester);

      expect(find.text('Jumlah percobaan: 1 kali'), findsOneWidget);

      final resetButton = find.byWidgetPredicate(
        (widget) =>
            widget is AppButton && widget.label == 'Reset Simulasi Retry',
      );

      final resetWidget = tester.widget<AppButton>(resetButton);

      expect(resetWidget.isDisabled, isTrue);
      expect(resetWidget.onPressed, isNull);

      await completeRetry(tester);

      expect(find.text('Jumlah percobaan: 1 kali'), findsOneWidget);

      expect(tester.takeException(), isNull);
    });

    // Memastikan retry berhasil setelah tiga detik
    testWidgets('RETRY-04: menampilkan success state', (tester) async {
      await pumpPreviewWidget(tester, const InteractiveRetryPreview());

      await startRetry(tester);
      await completeRetry(tester);

      expect(find.text('Koneksi berhasil'), findsOneWidget);

      expect(find.text('Status: Success'), findsOneWidget);

      expect(find.text('Rp130.000'), findsOneWidget);

      expect(find.text('Jumlah percobaan: 1 kali'), findsOneWidget);

      expect(tester.takeException(), isNull);
    });

    // Memastikan error dapat disimulasikan kembali
    testWidgets('RETRY-05: kembali ke error tanpa reset counter', (
      tester,
    ) async {
      await pumpPreviewWidget(tester, const InteractiveRetryPreview());

      await startRetry(tester);
      await completeRetry(tester);

      await tapPreview(tester, find.text('Simulasi Error Kembali'));

      await finishPreviewAnimation(tester);

      expect(find.text('Status: Error'), findsOneWidget);

      expect(find.text('Jumlah percobaan: 1 kali'), findsOneWidget);

      await startRetry(tester);
      await completeRetry(tester);

      expect(find.text('Jumlah percobaan: 2 kali'), findsOneWidget);

      expect(tester.takeException(), isNull);
    });

    // Memastikan reset menghapus seluruh counter
    testWidgets('RETRY-06: mereset status dan counter retry', (tester) async {
      await pumpPreviewWidget(tester, const InteractiveRetryPreview());

      await startRetry(tester);
      await completeRetry(tester);

      await tapPreview(tester, find.text('Reset Simulasi Retry'));

      await finishPreviewAnimation(tester);

      expect(find.text('Status: Error'), findsOneWidget);

      expect(find.text('Jumlah percobaan: 0 kali'), findsOneWidget);

      expect(tester.takeException(), isNull);
    });

    // Memastikan timer dibersihkan saat widget dihapus
    testWidgets('RETRY-07: dispose ketika retry berlangsung', (tester) async {
      await pumpPreviewWidget(
        tester,
        const InteractiveRetryPreview(),
        themeMode: ThemeMode.dark,
      );

      await startRetry(tester);

      expect(find.text('Status: Retrying'), findsOneWidget);

      // Menghapus widget sebelum timer selesai
      await disposePreview(tester);

      await tester.pump(const Duration(seconds: 5));

      expect(find.byType(InteractiveRetryPreview), findsNothing);

      expect(tester.takeException(), isNull);
    });
  });
}
