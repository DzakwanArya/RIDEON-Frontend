import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rideon/dev/design_system/widgets/interactive_empty_state_preview.dart';
import 'package:rideon/shared/widgets/app_empty_state.dart';

import 'design_system_test_helper.dart';

// Menambahkan data pendapatan simulasi
Future<void> addIncomePreview(WidgetTester tester) async {
  await tapPreview(tester, find.text('Tambah Pendapatan'));

  await finishPreviewAnimation(tester);
}

void main() {
  group('Interactive Empty State', () {
    // Memastikan kondisi awal belum memiliki data
    testWidgets('EMPTY-01: menampilkan kondisi data kosong', (tester) async {
      await pumpPreviewWidget(tester, const InteractiveEmptyStatePreview());

      expect(find.byType(AppEmptyState), findsOneWidget);

      expect(find.text('Belum ada pendapatan'), findsOneWidget);

      expect(find.text('Status: Empty'), findsOneWidget);

      expect(find.text('Jumlah data: 0'), findsOneWidget);

      expect(tester.takeException(), isNull);
    });

    // Memastikan data tersedia setelah penambahan
    testWidgets('EMPTY-02: menambahkan pendapatan dummy', (tester) async {
      await pumpPreviewWidget(tester, const InteractiveEmptyStatePreview());

      await addIncomePreview(tester);

      expect(find.byType(AppEmptyState), findsNothing);

      expect(find.text('Rp165.000'), findsWidgets);

      expect(find.text('Status: Data Available'), findsOneWidget);

      expect(find.text('Jumlah data: 1'), findsOneWidget);

      expect(tester.takeException(), isNull);
    });

    // Memastikan reset mengosongkan data kembali
    testWidgets('EMPTY-03: mengembalikan kondisi empty state', (tester) async {
      await pumpPreviewWidget(tester, const InteractiveEmptyStatePreview());

      await addIncomePreview(tester);

      await tapPreview(tester, find.text('Reset Data'));

      await finishPreviewAnimation(tester);

      expect(find.byType(AppEmptyState), findsOneWidget);

      expect(find.text('Status: Empty'), findsOneWidget);

      expect(find.text('Jumlah data: 0'), findsOneWidget);

      expect(find.text('Rp165.000'), findsNothing);

      expect(tester.takeException(), isNull);
    });

    // Memastikan interaksi berjalan pada dark mode
    testWidgets('EMPTY-04: menjalankan empty state pada dark mode', (
      tester,
    ) async {
      await pumpPreviewWidget(
        tester,
        const InteractiveEmptyStatePreview(),
        themeMode: ThemeMode.dark,
      );

      final context = tester.element(find.byType(InteractiveEmptyStatePreview));

      expect(Theme.of(context).brightness, Brightness.dark);

      await addIncomePreview(tester);

      expect(find.text('Status: Data Available'), findsOneWidget);

      await tapPreview(tester, find.text('Reset Data'));

      await finishPreviewAnimation(tester);

      expect(find.text('Status: Empty'), findsOneWidget);

      expect(tester.takeException(), isNull);
    });
  });
}
