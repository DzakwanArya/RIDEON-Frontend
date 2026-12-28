import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rideon/shared/widgets/app_text_field.dart';

import 'test_helper.dart';

void main() {
  group('AppTextField', () {
    // Menguji label dan placeholder
    testWidgets('Menampilkan label dan hint', (tester) async {
      await pumpTestWidget(
        tester,
        const AppTextField(label: 'Email', hint: 'Masukkan email'),
      );

      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Masukkan email'), findsOneWidget);
    });

    // Menguji perubahan nilai controller
    testWidgets('Menerima input pengguna', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await pumpTestWidget(tester, AppTextField(controller: controller));

      await tester.enterText(find.byType(TextFormField), 'driver@rideon.com');

      expect(controller.text, 'driver@rideon.com');
    });

    // Menguji callback perubahan input
    testWidgets('Menjalankan callback onChanged', (tester) async {
      String result = '';

      await pumpTestWidget(
        tester,
        AppTextField(onChanged: (value) => result = value),
      );

      await tester.enterText(find.byType(TextFormField), 'RIDEON');

      expect(result, 'RIDEON');
    });

    // Menguji validasi form
    testWidgets('Menampilkan pesan validasi', (tester) async {
      final formKey = GlobalKey<FormState>();

      await pumpTestWidget(
        tester,
        Form(
          key: formKey,
          child: AppTextField(
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Email wajib diisi';
              }

              return null;
            },
          ),
        ),
      );

      expect(formKey.currentState!.validate(), isFalse);

      await tester.pump();

      expect(find.text('Email wajib diisi'), findsOneWidget);
    });

    // Menguji password tersembunyi secara default
    testWidgets('Password tersembunyi secara default', (tester) async {
      await pumpTestWidget(tester, const AppTextField(isPassword: true));

      final field = tester.widget<EditableText>(find.byType(EditableText));

      expect(field.obscureText, isTrue);
    });

    // Menguji fitur show dan hide password
    testWidgets('Dapat menampilkan dan menyembunyikan password', (
      tester,
    ) async {
      await pumpTestWidget(tester, const AppTextField(isPassword: true));

      await tester.tap(find.byTooltip('Tampilkan password'));
      await tester.pump();

      expect(
        tester.widget<EditableText>(find.byType(EditableText)).obscureText,
        isFalse,
      );

      await tester.tap(find.byTooltip('Sembunyikan password'));
      await tester.pump();

      expect(
        tester.widget<EditableText>(find.byType(EditableText)).obscureText,
        isTrue,
      );
    });

    // Menguji pembatasan input angka
    testWidgets('Input formatter hanya menerima angka', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await pumpTestWidget(
        tester,
        AppTextField(
          controller: controller,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
      );

      await tester.enterText(find.byType(TextFormField), 'Rp150abc000');

      expect(controller.text, '150000');
    });

    // Menguji kondisi read-only dan disabled
    testWidgets('Mendukung read-only dan disabled', (tester) async {
      await pumpTestWidget(tester, const AppTextField(readOnly: true));

      expect(
        tester.widget<EditableText>(find.byType(EditableText)).readOnly,
        isTrue,
      );

      await pumpTestWidget(tester, const AppTextField(enabled: false));

      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    });
  });
}
