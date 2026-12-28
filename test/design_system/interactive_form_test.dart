import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rideon/dev/design_system/widgets/interactive_form_preview.dart';

import 'design_system_test_helper.dart';

// Mengisi input berdasarkan urutan field
Future<void> fillFormField(WidgetTester tester, int index, String value) async {
  final field = find.byType(TextFormField).at(index);

  await scrollToPreview(tester, field);

  await tester.enterText(field, value);
  await tester.pump();
}

// Mengisi seluruh form dengan data valid
Future<void> fillValidForm(WidgetTester tester) async {
  await fillFormField(tester, 0, 'Driver RIDEON');
  await fillFormField(tester, 1, 'driver@example.com');
  await fillFormField(tester, 2, 'Rideon123');
  await fillFormField(tester, 3, '150000');
  await fillFormField(tester, 4, 'Pendapatan hari ini');
}

void main() {
  group('Interactive Form Validation', () {
    // Memastikan lima input field tersedia
    testWidgets('FORM-01: menampilkan seluruh input field', (tester) async {
      await pumpPreviewWidget(tester, const InteractiveFormPreview());

      expect(find.byType(TextFormField), findsNWidgets(5));

      expect(find.text('Status: Belum divalidasi'), findsOneWidget);

      expect(tester.takeException(), isNull);
    });

    // Memastikan form kosong tidak lolos validasi
    testWidgets('FORM-02: menolak form kosong', (tester) async {
      await pumpPreviewWidget(tester, const InteractiveFormPreview());

      await tapPreview(tester, find.text('Validasi Form'));

      expect(find.text('Status: Form tidak valid'), findsOneWidget);

      final form = tester.state<FormState>(find.byType(Form));

      expect(form.validate(), isFalse);

      await tester.pump();

      expect(tester.takeException(), isNull);
    });

    // Memastikan input dengan format salah ditolak
    testWidgets('FORM-03: menolak format input tidak valid', (tester) async {
      await pumpPreviewWidget(tester, const InteractiveFormPreview());

      await fillFormField(tester, 0, 'Ab');
      await fillFormField(tester, 1, 'driver123');
      await fillFormField(tester, 2, '12345');
      await fillFormField(tester, 3, '0');

      await tapPreview(tester, find.text('Validasi Form'));

      expect(find.text('Status: Form tidak valid'), findsOneWidget);

      // Memastikan setiap field wajib memiliki error
      for (var index = 0; index < 4; index++) {
        final fieldState = tester.state<FormFieldState<String>>(
          find.byType(TextFormField).at(index),
        );

        expect(fieldState.hasError, isTrue);
      }

      expect(tester.takeException(), isNull);
    });

    // Memastikan seluruh input valid diterima
    testWidgets('FORM-04: menerima input yang valid', (tester) async {
      await pumpPreviewWidget(tester, const InteractiveFormPreview());

      await fillValidForm(tester);

      await tapPreview(tester, find.text('Validasi Form'));

      expect(find.text('Status: Form valid'), findsOneWidget);

      expect(
        find.text('Validasi berhasil! Seluruh input valid.'),
        findsOneWidget,
      );

      expect(tester.takeException(), isNull);
    });

    // Memastikan reset menghapus input dan status
    testWidgets('FORM-05: reset mengosongkan seluruh form', (tester) async {
      await pumpPreviewWidget(tester, const InteractiveFormPreview());

      await fillValidForm(tester);

      await tapPreview(tester, find.text('Validasi Form'));

      await tapPreview(tester, find.text('Reset Form'));

      for (var index = 0; index < 5; index++) {
        final field = tester.widget<TextFormField>(
          find.byType(TextFormField).at(index),
        );

        expect(field.controller?.text, isEmpty);

        final fieldState = tester.state<FormFieldState<String>>(
          find.byType(TextFormField).at(index),
        );

        expect(fieldState.hasError, isFalse);
      }

      expect(find.text('Status: Belum divalidasi'), findsOneWidget);

      expect(tester.takeException(), isNull);
    });
  });
}
