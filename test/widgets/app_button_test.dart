import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rideon/shared/widgets/app_button.dart';

import 'test_helper.dart';

void main() {
  group('AppButton', () {
    // Menguji tampilan label tombol
    testWidgets('Menampilkan label tombol', (tester) async {
      await pumpTestWidget(
        tester,
        AppButton(label: 'Simpan', onPressed: () {}),
      );

      expect(find.text('Simpan'), findsOneWidget);
    });

    // Menguji callback ketika tombol ditekan
    testWidgets('Menjalankan callback onPressed', (tester) async {
      int tapCount = 0;

      await pumpTestWidget(
        tester,
        AppButton(label: 'Simpan', onPressed: () => tapCount++),
      );

      await tester.tap(find.text('Simpan'));
      await tester.pump();

      expect(tapCount, 1);
    });

    // Menguji tombol dalam kondisi disabled
    testWidgets('Tombol disabled tidak menjalankan callback', (tester) async {
      int tapCount = 0;

      await pumpTestWidget(
        tester,
        AppButton(
          label: 'Simpan',
          isDisabled: true,
          onPressed: () => tapCount++,
        ),
      );

      await tester.tap(find.text('Simpan'));
      await tester.pump();

      expect(tapCount, 0);
    });

    // Menguji tampilan loading
    testWidgets('Menampilkan indikator loading', (tester) async {
      await pumpTestWidget(
        tester,
        AppButton(label: 'Simpan', isLoading: true, onPressed: () {}),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      expect(find.text('Memproses...'), findsOneWidget);
      expect(find.text('Simpan'), findsNothing);
    });

    // Mencegah tombol ditekan ketika loading
    testWidgets('Loading mencegah callback berulang', (tester) async {
      int tapCount = 0;

      await pumpTestWidget(
        tester,
        AppButton(
          label: 'Simpan',
          isLoading: true,
          onPressed: () => tapCount++,
        ),
      );

      await tester.tap(find.text('Memproses...'));
      await tester.pump();

      expect(tapCount, 0);
    });

    // Menguji tampilan ikon tombol
    testWidgets('Menampilkan ikon tombol', (tester) async {
      await pumpTestWidget(
        tester,
        AppButton(label: 'Tambah', icon: Icons.add, onPressed: () {}),
      );

      expect(find.byIcon(Icons.add), findsOneWidget);
    });

    // Menguji seluruh variasi tombol
    testWidgets('Seluruh variant dapat ditampilkan', (tester) async {
      for (final variant in AppButtonVariant.values) {
        await pumpTestWidget(
          tester,
          AppButton(label: variant.name, variant: variant, onPressed: () {}),
        );

        expect(find.text(variant.name), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  });
}
