import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rideon/shared/widgets/app_button.dart';
import 'package:rideon/shared/widgets/app_error_state.dart';

import 'test_helper.dart';

void main() {
  group('AppErrorState', () {
    // Menguji pesan default general error
    testWidgets('Menampilkan pesan error default', (tester) async {
      await pumpTestWidget(tester, const AppErrorState());

      expect(find.text('Terjadi kesalahan'), findsOneWidget);
    });

    // Menguji seluruh variasi error
    testWidgets('Seluruh variant menampilkan judul yang sesuai', (
      tester,
    ) async {
      const titles = {
        AppErrorStateVariant.general: 'Terjadi kesalahan',
        AppErrorStateVariant.network: 'Koneksi bermasalah',
        AppErrorStateVariant.server: 'Server sedang bermasalah',
        AppErrorStateVariant.timeout: 'Waktu koneksi habis',
        AppErrorStateVariant.unauthorized: 'Sesi tidak valid',
        AppErrorStateVariant.forbidden: 'Akses ditolak',
        AppErrorStateVariant.notFound: 'Data tidak ditemukan',
      };

      for (final entry in titles.entries) {
        await pumpTestWidget(tester, AppErrorState(variant: entry.key));

        expect(find.text(entry.value), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });

    // Menguji callback retry
    testWidgets('Menjalankan callback onRetry', (tester) async {
      int retryCount = 0;

      await pumpTestWidget(
        tester,
        AppErrorState(
          variant: AppErrorStateVariant.network,
          onRetry: () => retryCount++,
        ),
      );

      await tester.tap(find.text('Coba Lagi'));
      await tester.pump();

      expect(retryCount, 1);
    });

    // Menguji kondisi tanpa tombol retry
    testWidgets('Tidak menampilkan tombol tanpa callback', (tester) async {
      await pumpTestWidget(
        tester,
        const AppErrorState(variant: AppErrorStateVariant.forbidden),
      );

      expect(find.byType(AppButton), findsNothing);
    });

    // Menguji label aksi ketika sesi tidak valid
    testWidgets('Unauthorized menampilkan Masuk Kembali', (tester) async {
      await pumpTestWidget(
        tester,
        AppErrorState(
          variant: AppErrorStateVariant.unauthorized,
          onRetry: () {},
        ),
      );

      expect(find.text('Masuk Kembali'), findsOneWidget);
      expect(find.byIcon(Icons.login_rounded), findsOneWidget);
    });

    // Menguji loading dan pencegahan retry berulang
    testWidgets('Retry loading mencegah callback berulang', (tester) async {
      int retryCount = 0;

      await pumpTestWidget(
        tester,
        AppErrorState(
          variant: AppErrorStateVariant.network,
          isRetrying: true,
          onRetry: () => retryCount++,
        ),
      );

      expect(find.text('Memproses...'), findsOneWidget);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.tap(find.text('Memproses...'));
      await tester.pump();

      expect(retryCount, 0);
    });
  });
}
