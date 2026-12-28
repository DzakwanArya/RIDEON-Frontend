import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rideon/core/theme/app_theme.dart';
import 'package:rideon/shared/widgets/app_button.dart';
import 'package:rideon/shared/widgets/app_text_field.dart';

// Data pengujian input.
const String _initialName = 'Driver RIDEON';
const String _initialPassword = 'Rideon123';
const String _updatedName = 'Driver Baru';

// Jarak titik sentuhan dari batas komponen.
const double _edgeInset = 4.0;

// Menampilkan komponen dengan tema RIDEON.
Future<void> _pumpDisabledWidget(
  WidgetTester tester,
  Widget child, {
  required ThemeMode themeMode,
}) async {
  await tester.binding.setSurfaceSize(const Size(430, 932));

  addTearDown(() async {
    await tester.binding.setSurfaceSize(null);
  });

  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: Scaffold(
        body: SafeArea(
          child: Center(child: SizedBox(width: 280, child: child)),
        ),
      ),
    ),
  );

  await tester.pump();
}

// Mencari Material Button di dalam AppButton.
Finder _findMaterialButton() {
  return find.descendant(
    of: find.byType(AppButton),
    matching: find.byWidgetPredicate((widget) => widget is ButtonStyleButton),
  );
}

// Mencari EditableText di dalam AppTextField.
Finder _findEditableText() {
  return find.descendant(
    of: find.byType(AppTextField),
    matching: find.byType(EditableText),
  );
}

// Mencari tombol password visibility.
Finder _findPasswordButton() {
  return find.descendant(
    of: find.byType(AppTextField),
    matching: find.byType(IconButton),
  );
}

// Menentukan lima titik sentuhan.
Map<String, Offset> _getTouchPoints(Rect rect) {
  return {
    'Tengah': rect.center,
    'Atas': Offset(rect.center.dx, rect.top + _edgeInset),
    'Bawah': Offset(rect.center.dx, rect.bottom - _edgeInset),
    'Kiri': Offset(rect.left + _edgeInset, rect.center.dy),
    'Kanan': Offset(rect.right - _edgeInset, rect.center.dy),
  };
}

// Memastikan disabled button tidak menjalankan callback.
Future<void> _expectDisabledButton(
  WidgetTester tester, {
  required String componentName,
  required int Function() getCallbackCount,
}) async {
  final Finder button = _findMaterialButton();

  expect(button, findsOneWidget);

  final ButtonStyleButton materialButton = tester.widget<ButtonStyleButton>(
    button,
  );

  // Callback Material Button harus dinonaktifkan.
  expect(materialButton.onPressed, isNull);

  final Map<String, Offset> points = _getTouchPoints(tester.getRect(button));

  for (final entry in points.entries) {
    await tester.tapAt(entry.value);
    await tester.pump();

    expect(
      getCallbackCount(),
      0,
      reason:
          '$componentName menjalankan callback '
          'pada titik ${entry.key}.',
    );

    debugPrint('$componentName - ${entry.key}: PASS');
  }

  expect(tester.takeException(), isNull);
}

// Membersihkan widget sebelum controller dibuang.
Future<void> _disposeWidget(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());

  await tester.pump();
}

void main() {
  group('TTV-05 Disabled Component Verification', () {
    for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
      final String themeName = themeMode == ThemeMode.light
          ? 'Light Mode'
          : 'Dark Mode';

      // DIS-01 sampai DIS-05: seluruh variant button.
      for (final variant in [
        AppButtonVariant.primary,
        AppButtonVariant.secondary,
        AppButtonVariant.outlined,
        AppButtonVariant.text,
        AppButtonVariant.danger,
      ]) {
        testWidgets('Disabled ${variant.name} button '
            'tidak menjalankan callback - $themeName', (tester) async {
          int callbackCount = 0;

          await _pumpDisabledWidget(
            tester,
            AppButton(
              label: 'Simpan Pendapatan',
              variant: variant,
              isDisabled: true,
              fullWidth: true,
              onPressed: () => callbackCount++,
            ),
            themeMode: themeMode,
          );

          await _expectDisabledButton(
            tester,
            componentName: '$themeName - ${variant.name}',
            getCallbackCount: () => callbackCount,
          );

          expect(callbackCount, 0);

          await _disposeWidget(tester);
        });
      }

      // DIS-06: button tanpa callback.
      testWidgets('Button dengan callback null tidak aktif '
          '- $themeName', (tester) async {
        await _pumpDisabledWidget(
          tester,
          const AppButton(label: 'Simpan Pendapatan', onPressed: null),
          themeMode: themeMode,
        );

        final Finder button = _findMaterialButton();

        expect(button, findsOneWidget);

        final ButtonStyleButton materialButton = tester
            .widget<ButtonStyleButton>(button);

        expect(materialButton.onPressed, isNull);

        final points = _getTouchPoints(tester.getRect(button));

        for (final entry in points.entries) {
          await tester.tapAt(entry.value);
          await tester.pump();

          expect(tester.widget<ButtonStyleButton>(button).onPressed, isNull);

          expect(tester.takeException(), isNull);

          debugPrint(
            '$themeName - Null Callback '
            '${entry.key}: PASS',
          );
        }

        await _disposeWidget(tester);
      });

      // DIS-07: disabled input tidak menerima fokus.
      testWidgets('Disabled text field tidak menerima interaksi '
          '- $themeName', (tester) async {
        final controller = TextEditingController(text: _initialName);

        final focusNode = FocusNode();

        addTearDown(controller.dispose);
        addTearDown(focusNode.dispose);

        int changeCount = 0;
        int tapCount = 0;

        await _pumpDisabledWidget(
          tester,
          AppTextField(
            label: 'Nama Driver',
            controller: controller,
            focusNode: focusNode,
            enabled: false,
            onChanged: (_) => changeCount++,
            onTap: () => tapCount++,
          ),
          themeMode: themeMode,
        );

        final Finder field = find.byType(TextField);

        expect(field, findsOneWidget);

        expect(tester.widget<TextField>(field).enabled, isFalse);

        final Finder editable = _findEditableText();

        expect(editable, findsOneWidget);

        final points = _getTouchPoints(tester.getRect(editable));

        for (final entry in points.entries) {
          await tester.tapAt(entry.value);
          await tester.pump();

          expect(focusNode.hasFocus, isFalse);
          expect(tester.testTextInput.isVisible, isFalse);
          expect(controller.text, _initialName);
          expect(changeCount, 0);
          expect(tapCount, 0);

          debugPrint(
            '$themeName - Disabled Input '
            '${entry.key}: PASS',
          );
        }

        expect(tester.takeException(), isNull);

        await _disposeWidget(tester);
      });

      // DIS-08: password disabled tidak dapat di-toggle.
      testWidgets('Disabled password visibility tidak berubah '
          '- $themeName', (tester) async {
        final controller = TextEditingController(text: _initialPassword);

        final focusNode = FocusNode();

        addTearDown(controller.dispose);
        addTearDown(focusNode.dispose);

        await _pumpDisabledWidget(
          tester,
          AppTextField(
            label: 'Password',
            controller: controller,
            focusNode: focusNode,
            isPassword: true,
            enabled: false,
          ),
          themeMode: themeMode,
        );

        final Finder editable = _findEditableText();

        expect(editable, findsOneWidget);

        expect(tester.widget<EditableText>(editable).obscureText, isTrue);

        final Finder passwordButton = _findPasswordButton();

        expect(passwordButton, findsOneWidget);

        final points = _getTouchPoints(tester.getRect(passwordButton));

        for (final entry in points.entries) {
          await tester.tapAt(entry.value);
          await tester.pump();

          expect(
            tester.widget<EditableText>(editable).obscureText,
            isTrue,
            reason:
                'Password berubah pada titik '
                '${entry.key}.',
          );

          expect(controller.text, _initialPassword);
          expect(focusNode.hasFocus, isFalse);
          expect(tester.testTextInput.isVisible, isFalse);

          debugPrint(
            '$themeName - Disabled Password '
            '${entry.key}: PASS',
          );
        }

        expect(tester.takeException(), isNull);

        await _disposeWidget(tester);
      });

      // DIS-09: read-only tetap tidak dapat diedit.
      testWidgets('Read-only text field tidak dapat diedit '
          '- $themeName', (tester) async {
        final controller = TextEditingController(text: _initialName);

        final focusNode = FocusNode();

        addTearDown(controller.dispose);
        addTearDown(focusNode.dispose);

        int changeCount = 0;

        await _pumpDisabledWidget(
          tester,
          AppTextField(
            label: 'Nama Driver',
            controller: controller,
            focusNode: focusNode,
            enabled: true,
            readOnly: true,
            onChanged: (_) => changeCount++,
          ),
          themeMode: themeMode,
        );

        final Finder editable = _findEditableText();

        expect(editable, findsOneWidget);

        expect(tester.widget<EditableText>(editable).readOnly, isTrue);

        // Read-only masih boleh menerima fokus.
        await tester.tap(editable);
        await tester.pump();

        expect(tester.testTextInput.isVisible, isFalse);

        // Menguji aksi edit melalui shortcut Flutter.
        final EditableTextState editableState = tester.state<EditableTextState>(
          editable,
        );

        controller.selection = TextSelection.collapsed(
          offset: controller.text.length,
        );

        await tester.pump();

        Actions.maybeInvoke(
          editableState.context,
          const DeleteCharacterIntent(forward: false),
        );

        await tester.pump();

        expect(controller.text, _initialName);
        expect(changeCount, 0);
        expect(tester.takeException(), isNull);

        debugPrint('$themeName - Read-only Input: PASS');

        await _disposeWidget(tester);
      });

      // DIS-10: komponen kembali aktif setelah enabled.
      testWidgets('Disabled-to-enabled state transition '
          '- $themeName', (tester) async {
        final controller = TextEditingController(text: _initialName);

        final focusNode = FocusNode();

        final enabledNotifier = ValueNotifier<bool>(false);

        addTearDown(controller.dispose);
        addTearDown(focusNode.dispose);
        addTearDown(enabledNotifier.dispose);

        int callbackCount = 0;
        int changeCount = 0;

        await _pumpDisabledWidget(
          tester,
          ValueListenableBuilder<bool>(
            valueListenable: enabledNotifier,
            builder: (context, enabled, child) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppButton(
                    label: 'Simpan Pendapatan',
                    isDisabled: !enabled,
                    onPressed: () => callbackCount++,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Nama Driver',
                    controller: controller,
                    focusNode: focusNode,
                    enabled: enabled,
                    onChanged: (_) => changeCount++,
                  ),
                ],
              );
            },
          ),
          themeMode: themeMode,
        );

        final Finder button = _findMaterialButton();
        final Finder editable = _findEditableText();

        expect(button, findsOneWidget);
        expect(editable, findsOneWidget);

        // Memeriksa kondisi awal disabled.
        await tester.tapAt(tester.getCenter(button));
        await tester.pump();

        expect(callbackCount, 0);

        await tester.tapAt(tester.getCenter(editable));
        await tester.pump();

        expect(focusNode.hasFocus, isFalse);
        expect(controller.text, _initialName);
        expect(changeCount, 0);

        // Mengaktifkan kembali komponen.
        enabledNotifier.value = true;
        await tester.pumpAndSettle();

        expect(tester.widget<ButtonStyleButton>(button).onPressed, isNotNull);

        await tester.tap(button);
        await tester.pumpAndSettle();

        expect(callbackCount, 1);

        await tester.tap(editable);
        await tester.pump();

        expect(focusNode.hasFocus, isTrue);

        await tester.enterText(editable, _updatedName);

        await tester.pump();

        expect(controller.text, _updatedName);
        expect(changeCount, greaterThan(0));

        debugPrint('$themeName - Enabled Transition: PASS');

        // Menonaktifkan kembali komponen.
        enabledNotifier.value = false;
        await tester.pumpAndSettle();

        await tester.tapAt(tester.getCenter(button));
        await tester.pump();

        expect(callbackCount, 1);

        await tester.tapAt(tester.getCenter(editable));
        await tester.pump();

        expect(focusNode.hasFocus, isFalse);
        expect(controller.text, _updatedName);
        expect(tester.testTextInput.isVisible, isFalse);
        expect(tester.takeException(), isNull);

        debugPrint('$themeName - Disabled Again: PASS');

        await _disposeWidget(tester);
      });
    }
  });
}
