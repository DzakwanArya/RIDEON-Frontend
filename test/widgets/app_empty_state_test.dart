import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rideon/shared/widgets/app_button.dart';
import 'package:rideon/shared/widgets/app_empty_state.dart';

import 'test_helper.dart';

void main() {
  group('AppEmptyState', () {
    // Menguji informasi empty state
    testWidgets('Menampilkan title dan description', (tester) async {
      await pumpTestWidget(
        tester,
        const AppEmptyState(
          title: 'Belum ada pendapatan',
          description: 'Catat pendapatan pertamamu.',
        ),
      );

      expect(find.text('Belum ada pendapatan'), findsOneWidget);

      expect(find.text('Catat pendapatan pertamamu.'), findsOneWidget);
    });

    // Menguji kondisi tanpa tombol aksi
    testWidgets('Tidak menampilkan tombol tanpa callback', (tester) async {
      await pumpTestWidget(
        tester,
        const AppEmptyState(
          title: 'Belum ada data',
          description: 'Data belum tersedia.',
          actionLabel: 'Tambah Data',
        ),
      );

      expect(find.byType(AppButton), findsNothing);
    });

    // Menguji tombol aksi empty state
    testWidgets('Menjalankan callback onAction', (tester) async {
      int tapCount = 0;

      await pumpTestWidget(
        tester,
        AppEmptyState(
          title: 'Belum ada pendapatan',
          description: 'Tambahkan pendapatan.',
          actionLabel: 'Tambah Pendapatan',
          actionIcon: Icons.add,
          onAction: () => tapCount++,
        ),
      );

      await tester.tap(find.text('Tambah Pendapatan'));
      await tester.pump();

      expect(tapCount, 1);
    });

    // Menguji custom illustration
    testWidgets('Mendukung custom illustration', (tester) async {
      await pumpTestWidget(
        tester,
        const AppEmptyState(
          title: 'Belum ada kendaraan',
          description: 'Tambahkan kendaraan.',
          illustration: Icon(
            Icons.two_wheeler,
            key: Key('custom-illustration'),
          ),
        ),
      );

      expect(find.byKey(const Key('custom-illustration')), findsOneWidget);

      expect(find.byIcon(Icons.inbox_outlined), findsNothing);
    });
  });
}
