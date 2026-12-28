import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rideon/core/theme/app_theme.dart';
import 'package:rideon/shared/widgets/app_text_field.dart';

const Size _screenSize = Size(430, 932);

const String _driverLabel = 'Nama Driver';
const String _driverHint = 'Contoh: Budi Santoso';
const String _driverName = 'Driver RIDEON';
const String _updatedDriverName = 'Driver Baru RIDEON';

const String _emailLabel = 'Email';
const String _emailHint = 'Masukkan email';
const String _invalidEmail = 'driver123';
const String _validEmail = 'driver@example.com';
const String _validationError = 'Format email tidak valid.';

const String _multilineLabel = 'Catatan Pendapatan';
const String _multilineHint = 'Masukkan catatan pendapatan';
const String _multilineValue =
    'Pendapatan ShopeeFood\nPendapatan GoFood\nTip Customer';

// Menyiapkan ukuran layar pengujian
Future<void> _configureScreen(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(_screenSize);

  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.binding.setSurfaceSize(null);
  });
}

// Menyiapkan pembersihan controller dan focus node
void _registerCleanup(
  WidgetTester tester,
  TextEditingController controller,
  FocusNode focusNode,
) {
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());

    controller.dispose();
    focusNode.dispose();
  });
}

// Menyelesaikan animasi dengan durasi terbatas
Future<void> _finishAnimation(WidgetTester tester) async {
  await tester.pump();

  for (int i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }

  await tester.pump();
}

// Menyiapkan input dengan tema pengujian
Future<void> _pumpInput(
  WidgetTester tester, {
  required ThemeMode themeMode,
  required Widget child,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: SizedBox(width: double.infinity, child: child),
          ),
        ),
      ),
    ),
  );

  await _finishAnimation(tester);

  final context = tester.element(find.byType(AppTextField));

  expect(
    Theme.of(context).brightness,
    themeMode == ThemeMode.dark ? Brightness.dark : Brightness.light,
  );
}

// Mencari editable text di dalam AppTextField
Finder _findEditableText() {
  return find.descendant(
    of: find.byType(AppTextField),
    matching: find.byType(EditableText),
  );
}

// Mencari Material TextField
Finder _findMaterialTextField() {
  return find.descendant(
    of: find.byType(AppTextField),
    matching: find.byType(TextField),
  );
}

// Mengambil semantic node input
SemanticsNode _getInputNode(WidgetTester tester) {
  final finder = _findEditableText();

  expect(finder, findsOneWidget);

  return tester.getSemantics(finder);
}

// Mengambil semantic data terbaru
SemanticsData _getInputData(WidgetTester tester) {
  return _getInputNode(tester).getSemanticsData();
}

// Memeriksa role input menggunakan API terbaru
void _expectTextFieldRole(WidgetTester tester) {
  final data = _getInputData(tester);

  expect(
    data.flagsCollection.isTextField,
    isTrue,
    reason: 'Input harus memiliki semantic text field role.',
  );
}

// Memeriksa enabled state tanpa deprecated API
void _expectEnabledState(WidgetTester tester, bool expected) {
  final data = _getInputData(tester);

  final semanticEnabled = data.flagsCollection.isEnabled.toBoolOrNull();

  expect(
    semanticEnabled,
    isNotNull,
    reason: 'Input harus menyediakan enabled state.',
  );

  expect(
    semanticEnabled,
    expected,
    reason: 'Semantic enabled state harus sesuai.',
  );

  final textField = tester.widget<TextField>(_findMaterialTextField());

  expect(textField.enabled, expected);
}

// Menyeragamkan teks untuk pemeriksaan semantics
String _normalizeText(String value) {
  return value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}

// Memeriksa label tanpa false positive dari hint
void _expectAccessibleLabel(WidgetTester tester, String expectedLabel) {
  final data = _getInputData(tester);

  final normalizedLabel = _normalizeText(data.label);
  final normalizedExpected = _normalizeText(expectedLabel);

  final pattern = RegExp(
    r'(^|[^a-z0-9])' + RegExp.escape(normalizedExpected) + r'($|[^a-z0-9])',
  );

  expect(
    pattern.allMatches(normalizedLabel).length,
    1,
    reason: 'Label harus tersedia tepat satu kali pada semantic input.',
  );
}

// Memeriksa hint pada label gabungan atau semantic hint
void _expectAccessibleHint(WidgetTester tester, String expectedHint) {
  final data = _getInputData(tester);

  final accessibleText = _normalizeText('${data.label} ${data.hint}');

  expect(
    accessibleText,
    contains(_normalizeText(expectedHint)),
    reason: 'Petunjuk input harus tersedia pada semantics.',
  );
}

// Memeriksa nilai input pada semantic tree
void _expectSemanticValue(WidgetTester tester, String expectedValue) {
  final data = _getInputData(tester);

  expect(
    data.value,
    expectedValue,
    reason: 'Semantic value harus sesuai nilai controller.',
  );
}

// Memeriksa ketersediaan aksi pengubahan teks
void _expectSetTextAction(WidgetTester tester, bool expected) {
  final data = _getInputData(tester);

  expect(
    data.hasAction(SemanticsAction.setText),
    expected,
    reason: 'Set text action harus sesuai kondisi input.',
  );
}

// Menjalankan aksi melalui semantic node
Future<void> _performSemanticAction(
  WidgetTester tester,
  SemanticsAction action, {
  Object? arguments,
}) async {
  final node = _getInputNode(tester);
  final data = node.getSemanticsData();

  expect(
    data.hasAction(action),
    isTrue,
    reason: 'Semantic action harus tersedia sebelum dijalankan.',
  );

  final owner = node.owner;

  expect(owner, isNotNull);

  owner!.performAction(node.id, action, arguments);

  await _finishAnimation(tester);
}

// Menampilkan informasi semantic input
void _printInputSemantics(
  WidgetTester tester,
  String modeName,
  String componentName,
) {
  final data = _getInputData(tester);
  final flags = data.flagsCollection;

  final enabled = flags.isEnabled.toBoolOrNull();
  final focused = flags.isFocused.toBoolOrNull();

  debugPrint('$modeName - $componentName Label: ${data.label}');

  debugPrint('$modeName - $componentName Hint: ${data.hint}');

  debugPrint('$modeName - $componentName Value: ${data.value}');

  debugPrint(
    '$modeName - $componentName Text Field Role: '
    '${flags.isTextField}',
  );

  debugPrint('$modeName - $componentName Enabled: $enabled');

  debugPrint(
    '$modeName - $componentName Read Only: '
    '${flags.isReadOnly}',
  );

  debugPrint(
    '$modeName - $componentName Multiline: '
    '${flags.isMultiline}',
  );

  debugPrint(
    '$modeName - $componentName Focusable: '
    '${focused != null}',
  );

  debugPrint('$modeName - $componentName Focused: $focused');

  debugPrint(
    '$modeName - $componentName Focus Action: '
    '${data.hasAction(SemanticsAction.focus)}',
  );

  debugPrint(
    '$modeName - $componentName Tap Action: '
    '${data.hasAction(SemanticsAction.tap)}',
  );

  debugPrint(
    '$modeName - $componentName Set Text Action: '
    '${data.hasAction(SemanticsAction.setText)}',
  );

  debugPrint('$modeName - $componentName Semantics: $data');
}

// Memvalidasi format email
String? _validateEmail(String? value) {
  final email = value?.trim() ?? '';

  final pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  if (!pattern.hasMatch(email)) {
    return _validationError;
  }

  return null;
}

// Memeriksa pesan validasi pada semantic tree
void _expectAccessibleError(WidgetTester tester, String expectedError) {
  final finder = find.bySemanticsLabel(RegExp(RegExp.escape(expectedError)));

  expect(
    finder,
    findsWidgets,
    reason: 'Pesan validasi harus tersedia pada semantic tree.',
  );
}

// Memastikan tidak ada rendering exception
void _expectNoException(WidgetTester tester) {
  expect(tester.takeException(), isNull);
}

void main() {
  group('SEM-03 Input Field Semantics', () {
    for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
      final modeName = themeMode == ThemeMode.light
          ? 'Light Mode'
          : 'Dark Mode';

      // INP-01: Semantic role input
      testWidgets('INP-01 Text Field Role - $modeName', (tester) async {
        await _configureScreen(tester);

        final controller = TextEditingController();
        final focusNode = FocusNode();

        _registerCleanup(tester, controller, focusNode);

        await _pumpInput(
          tester,
          themeMode: themeMode,
          child: AppTextField(
            label: _driverLabel,
            hint: _driverHint,
            controller: controller,
            focusNode: focusNode,
            prefixIcon: Icons.person_outline,
          ),
        );

        _printInputSemantics(tester, modeName, 'Text Field Role');

        _expectTextFieldRole(tester);
        _expectEnabledState(tester, true);

        final data = _getInputData(tester);

        expect(data.flagsCollection.isReadOnly, isFalse);
        expect(data.flagsCollection.isMultiline, isFalse);

        _expectNoException(tester);

        debugPrint('$modeName - Text Field Role: PASS');
        debugPrint('$modeName - Enabled State: PASS');
        debugPrint('$modeName - Editable Single Line: PASS');
      });

      // INP-02: Label, hint, dan persistensi nama input
      testWidgets('INP-02 Accessible Label and Hint - $modeName', (
        tester,
      ) async {
        await _configureScreen(tester);

        final controller = TextEditingController();
        final focusNode = FocusNode();

        _registerCleanup(tester, controller, focusNode);

        // Memastikan data pengujian tidak saling mengandung
        expect(
          _normalizeText(_driverHint),
          isNot(contains(_normalizeText(_driverLabel))),
        );

        await _pumpInput(
          tester,
          themeMode: themeMode,
          child: AppTextField(
            label: _driverLabel,
            hint: _driverHint,
            controller: controller,
            focusNode: focusNode,
            prefixIcon: Icons.person_outline,
          ),
        );

        expect(find.text(_driverLabel), findsOneWidget);
        expect(find.text(_driverHint), findsOneWidget);

        // Kondisi input kosong dan belum fokus
        _printInputSemantics(tester, modeName, 'Empty Unfocused Input');

        _expectTextFieldRole(tester);
        _expectAccessibleLabel(tester, _driverLabel);
        _expectAccessibleHint(tester, _driverHint);
        _expectSemanticValue(tester, '');

        debugPrint('$modeName - Empty Unfocused Label: PASS');

        // Kondisi input kosong dan mendapatkan fokus
        focusNode.requestFocus();

        await _finishAnimation(tester);

        expect(focusNode.hasFocus, isTrue);

        _printInputSemantics(tester, modeName, 'Empty Focused Input');

        _expectAccessibleLabel(tester, _driverLabel);
        _expectAccessibleHint(tester, _driverHint);

        debugPrint('$modeName - Empty Focused Label: PASS');

        // Kondisi input terisi dan masih fokus
        await tester.enterText(_findEditableText(), _driverName);

        await _finishAnimation(tester);

        _printInputSemantics(tester, modeName, 'Filled Focused Input');

        _expectAccessibleLabel(tester, _driverLabel);
        _expectSemanticValue(tester, _driverName);

        expect(controller.text, _driverName);

        debugPrint('$modeName - Filled Focused Label: PASS');

        // Kondisi input terisi setelah kehilangan fokus
        focusNode.unfocus();

        await _finishAnimation(tester);

        expect(focusNode.hasFocus, isFalse);

        _printInputSemantics(tester, modeName, 'Filled Unfocused Input');

        _expectAccessibleLabel(tester, _driverLabel);
        _expectSemanticValue(tester, _driverName);
        _expectTextFieldRole(tester);
        _expectEnabledState(tester, true);

        expect(find.text(_driverLabel), findsOneWidget);

        _expectNoException(tester);

        debugPrint('$modeName - Filled Unfocused Label: PASS');

        debugPrint('$modeName - Independent Label and Hint: PASS');

        debugPrint('$modeName - Label Persistence: 4/4 PASS');
      });

      // INP-03: Nilai awal input
      testWidgets('INP-03 Initial Input Value - $modeName', (tester) async {
        await _configureScreen(tester);

        final controller = TextEditingController(text: _driverName);

        final focusNode = FocusNode();

        _registerCleanup(tester, controller, focusNode);

        await _pumpInput(
          tester,
          themeMode: themeMode,
          child: AppTextField(
            label: _driverLabel,
            hint: _driverHint,
            controller: controller,
            focusNode: focusNode,
          ),
        );

        _printInputSemantics(tester, modeName, 'Initial Input Value');

        _expectTextFieldRole(tester);
        _expectAccessibleLabel(tester, _driverLabel);
        _expectSemanticValue(tester, _driverName);

        expect(controller.text, _driverName);

        _expectNoException(tester);

        debugPrint('$modeName - Initial Semantic Value: PASS');

        debugPrint('$modeName - Controller Synchronization: PASS');
      });

      // INP-04: Mengubah nilai melalui semantic action
      testWidgets('INP-04 Semantic Set Text Action - $modeName', (
        tester,
      ) async {
        await _configureScreen(tester);

        final controller = TextEditingController();
        final focusNode = FocusNode();

        _registerCleanup(tester, controller, focusNode);

        final changedValues = <String>[];

        await _pumpInput(
          tester,
          themeMode: themeMode,
          child: AppTextField(
            label: _driverLabel,
            hint: _driverHint,
            controller: controller,
            focusNode: focusNode,
            onChanged: changedValues.add,
          ),
        );

        focusNode.requestFocus();

        await _finishAnimation(tester);

        _printInputSemantics(tester, modeName, 'Editable Input');

        _expectSetTextAction(tester, true);

        // Mengisi teks melalui semantic action
        await _performSemanticAction(
          tester,
          SemanticsAction.setText,
          arguments: _driverName,
        );

        expect(controller.text, _driverName);

        _expectSemanticValue(tester, _driverName);
        _expectAccessibleLabel(tester, _driverLabel);

        // Mengubah nilai melalui semantic action
        await _performSemanticAction(
          tester,
          SemanticsAction.setText,
          arguments: _updatedDriverName,
        );

        expect(controller.text, _updatedDriverName);

        _expectSemanticValue(tester, _updatedDriverName);
        _expectAccessibleLabel(tester, _driverLabel);

        expect(changedValues, [_driverName, _updatedDriverName]);

        focusNode.unfocus();

        await _finishAnimation(tester);

        _expectNoException(tester);

        debugPrint('$modeName - Semantic Set Text: 2/2 PASS');

        debugPrint('$modeName - Input Change Callbacks: 2/2 PASS');
      });

      // INP-05: Focus state dan semantic focus action
      testWidgets('INP-05 Focus State - $modeName', (tester) async {
        await _configureScreen(tester);

        final controller = TextEditingController();
        final focusNode = FocusNode();

        _registerCleanup(tester, controller, focusNode);

        await _pumpInput(
          tester,
          themeMode: themeMode,
          child: AppTextField(
            label: _driverLabel,
            hint: _driverHint,
            controller: controller,
            focusNode: focusNode,
          ),
        );

        final initialData = _getInputData(tester);

        _printInputSemantics(tester, modeName, 'Unfocused Input');

        expect(initialData.flagsCollection.isFocused.toBoolOrNull(), isFalse);

        expect(focusNode.hasFocus, isFalse);

        await _performSemanticAction(tester, SemanticsAction.focus);

        expect(focusNode.hasFocus, isTrue);

        expect(
          _getInputData(tester).flagsCollection.isFocused.toBoolOrNull(),
          isTrue,
        );

        _printInputSemantics(tester, modeName, 'Focused Input');

        focusNode.unfocus();

        await _finishAnimation(tester);

        expect(focusNode.hasFocus, isFalse);

        expect(
          _getInputData(tester).flagsCollection.isFocused.toBoolOrNull(),
          isFalse,
        );

        _expectNoException(tester);

        debugPrint('$modeName - Focus State Transition: 3/3 PASS');
      });

      // INP-06: Input dalam kondisi disabled
      testWidgets('INP-06 Disabled Input - $modeName', (tester) async {
        await _configureScreen(tester);

        final controller = TextEditingController(text: _driverName);

        final focusNode = FocusNode();

        _registerCleanup(tester, controller, focusNode);

        int callbackCount = 0;

        await _pumpInput(
          tester,
          themeMode: themeMode,
          child: AppTextField(
            label: _driverLabel,
            hint: _driverHint,
            controller: controller,
            focusNode: focusNode,
            enabled: false,
            onChanged: (_) {
              callbackCount++;
            },
          ),
        );

        _printInputSemantics(tester, modeName, 'Disabled Input');

        _expectTextFieldRole(tester);
        _expectAccessibleLabel(tester, _driverLabel);
        _expectEnabledState(tester, false);
        _expectSetTextAction(tester, false);

        final data = _getInputData(tester);

        expect(data.hasAction(SemanticsAction.focus), isFalse);

        // Memastikan input disabled tidak dapat difokuskan
        for (int attempt = 0; attempt < 5; attempt++) {
          await tester.tap(_findMaterialTextField());
          await tester.pump();

          expect(focusNode.hasFocus, isFalse);
        }

        expect(tester.testTextInput.isVisible, isFalse);
        expect(controller.text, _driverName);
        expect(callbackCount, 0);

        _expectSemanticValue(tester, _driverName);
        _expectNoException(tester);

        debugPrint('$modeName - Disabled Semantic State: PASS');

        debugPrint('$modeName - Disabled Set Text: UNAVAILABLE');

        debugPrint('$modeName - Disabled Touch Attempts: 5/5 BLOCKED');
      });

      // INP-07: Input dalam kondisi read-only
      testWidgets('INP-07 Read-only Input - $modeName', (tester) async {
        await _configureScreen(tester);

        final controller = TextEditingController(text: _driverName);

        final focusNode = FocusNode();

        _registerCleanup(tester, controller, focusNode);

        int callbackCount = 0;

        await _pumpInput(
          tester,
          themeMode: themeMode,
          child: AppTextField(
            label: _driverLabel,
            hint: _driverHint,
            controller: controller,
            focusNode: focusNode,
            readOnly: true,
            onChanged: (_) {
              callbackCount++;
            },
          ),
        );

        _printInputSemantics(tester, modeName, 'Read-only Input');

        _expectTextFieldRole(tester);
        _expectAccessibleLabel(tester, _driverLabel);
        _expectEnabledState(tester, true);

        expect(_getInputData(tester).flagsCollection.isReadOnly, isTrue);

        _expectSetTextAction(tester, false);

        await tester.tap(_findMaterialTextField());

        await _finishAnimation(tester);

        _expectSetTextAction(tester, false);
        _expectSemanticValue(tester, _driverName);

        expect(controller.text, _driverName);
        expect(callbackCount, 0);

        focusNode.unfocus();

        await _finishAnimation(tester);

        _expectNoException(tester);

        debugPrint('$modeName - Read-only Semantic State: PASS');

        debugPrint('$modeName - Read-only Set Text: UNAVAILABLE');

        debugPrint('$modeName - Read-only Value Preservation: PASS');
      });

      // INP-08: Input dengan beberapa baris
      testWidgets('INP-08 Multiline Input - $modeName', (tester) async {
        await _configureScreen(tester);

        final controller = TextEditingController(text: _multilineValue);

        final focusNode = FocusNode();

        _registerCleanup(tester, controller, focusNode);

        await _pumpInput(
          tester,
          themeMode: themeMode,
          child: AppTextField(
            label: _multilineLabel,
            hint: _multilineHint,
            controller: controller,
            focusNode: focusNode,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            maxLines: 5,
          ),
        );

        _printInputSemantics(tester, modeName, 'Multiline Input');

        _expectTextFieldRole(tester);
        _expectAccessibleLabel(tester, _multilineLabel);

        expect(_getInputData(tester).flagsCollection.isMultiline, isTrue);

        _expectSemanticValue(tester, _multilineValue);

        final editableText = tester.widget<EditableText>(_findEditableText());

        expect(editableText.maxLines, 5);
        expect(controller.text.split('\n').length, 3);

        _expectNoException(tester);

        debugPrint('$modeName - Multiline Semantic Flag: PASS');

        debugPrint('$modeName - Multiline Semantic Value: PASS');

        debugPrint('$modeName - Multiline Content: 3/3 lines PASS');
      });

      // INP-09: Aksesibilitas pesan validasi
      testWidgets('INP-09 Validation Error - $modeName', (tester) async {
        await _configureScreen(tester);

        final controller = TextEditingController(text: _invalidEmail);

        final focusNode = FocusNode();
        final formKey = GlobalKey<FormState>();

        _registerCleanup(tester, controller, focusNode);

        await _pumpInput(
          tester,
          themeMode: themeMode,
          child: Form(
            key: formKey,
            child: AppTextField(
              label: _emailLabel,
              hint: _emailHint,
              controller: controller,
              focusNode: focusNode,
              keyboardType: TextInputType.emailAddress,
              validator: _validateEmail,
            ),
          ),
        );

        expect(formKey.currentState!.validate(), isFalse);

        await _finishAnimation(tester);

        expect(find.text(_validationError), findsOneWidget);

        _printInputSemantics(tester, modeName, 'Invalid Email Input');

        _expectAccessibleError(tester, _validationError);
        _expectTextFieldRole(tester);
        _expectAccessibleLabel(tester, _emailLabel);
        _expectSemanticValue(tester, _invalidEmail);

        _expectNoException(tester);

        debugPrint('$modeName - Validation Error Rendering: PASS');

        debugPrint('$modeName - Accessible Validation Error: PASS');

        debugPrint('$modeName - Invalid Value Preservation: PASS');
      });

      // INP-10: Pemulihan setelah validasi berhasil
      testWidgets('INP-10 Validation State Recovery - $modeName', (
        tester,
      ) async {
        await _configureScreen(tester);

        final controller = TextEditingController(text: _invalidEmail);

        final focusNode = FocusNode();
        final formKey = GlobalKey<FormState>();

        _registerCleanup(tester, controller, focusNode);

        await _pumpInput(
          tester,
          themeMode: themeMode,
          child: Form(
            key: formKey,
            child: AppTextField(
              label: _emailLabel,
              hint: _emailHint,
              controller: controller,
              focusNode: focusNode,
              keyboardType: TextInputType.emailAddress,
              validator: _validateEmail,
            ),
          ),
        );

        // Memastikan kondisi awal tidak valid
        expect(formKey.currentState!.validate(), isFalse);

        await _finishAnimation(tester);

        _expectAccessibleError(tester, _validationError);

        debugPrint('$modeName - Invalid State: PASS');

        // Memperbaiki nilai melalui semantic action
        focusNode.requestFocus();

        await _finishAnimation(tester);

        await _performSemanticAction(
          tester,
          SemanticsAction.setText,
          arguments: _validEmail,
        );

        expect(controller.text, _validEmail);

        _expectSemanticValue(tester, _validEmail);

        debugPrint('$modeName - Semantic Value Correction: PASS');

        // Memastikan pesan error tidak tersedia lagi
        expect(formKey.currentState!.validate(), isTrue);

        await _finishAnimation(tester);

        expect(find.text(_validationError), findsNothing);

        expect(
          find.bySemanticsLabel(RegExp(RegExp.escape(_validationError))),
          findsNothing,
        );

        _expectTextFieldRole(tester);
        _expectAccessibleLabel(tester, _emailLabel);
        _expectEnabledState(tester, true);

        _printInputSemantics(tester, modeName, 'Recovered Email Input');

        focusNode.unfocus();

        await _finishAnimation(tester);

        _expectNoException(tester);

        debugPrint('$modeName - Validation Error Removal: PASS');

        debugPrint('$modeName - Validation Recovery: 3/3 PASS');
      });
    }
  });
}
