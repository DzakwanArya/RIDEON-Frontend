import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rideon/core/theme/app_theme.dart';
import 'package:rideon/shared/widgets/app_text_field.dart';

const Size _screenSize = Size(430, 932);

const String _passwordLabel = 'Password';
const String _passwordHint = 'Masukkan kata sandi';
const String _dummyPassword = 'Rideon123';

const String _showPasswordLabel = 'Tampilkan password';
const String _hidePasswordLabel = 'Sembunyikan password';

// Menyelesaikan animasi dengan durasi terbatas
Future<void> _finishAnimation(WidgetTester tester) async {
  await tester.pump();

  for (int i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }

  await tester.pump();
}

// Menyiapkan password field pada tema pengujian
Future<TextEditingController> _pumpPasswordField(
  WidgetTester tester, {
  required ThemeMode themeMode,
  bool enabled = true,
  bool readOnly = false,
  ValueChanged<String>? onChanged,
}) async {
  await tester.binding.setSurfaceSize(_screenSize);

  final controller = TextEditingController(text: _dummyPassword);

  final focusNode = FocusNode();

  // Membersihkan resource setelah pengujian
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());

    controller.dispose();
    focusNode.dispose();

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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              child: AppTextField(
                label: _passwordLabel,
                hint: _passwordHint,
                controller: controller,
                focusNode: focusNode,
                prefixIcon: Icons.lock_outline,
                isPassword: true,
                enabled: enabled,
                readOnly: readOnly,
                onChanged: onChanged,
              ),
            ),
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

  return controller;
}

// Mencari editable text pada password field
Finder _findEditableText() {
  return find.descendant(
    of: find.byType(AppTextField),
    matching: find.byType(EditableText),
  );
}

// Mencari tombol visibilitas password
Finder _findVisibilityButton() {
  return find.descendant(
    of: find.byType(AppTextField),
    matching: find.byType(IconButton),
  );
}

// Mengambil widget editable text
EditableText _getEditableText(WidgetTester tester) {
  final finder = _findEditableText();

  expect(finder, findsOneWidget);

  return tester.widget<EditableText>(finder);
}

// Mengambil semantic node password field
SemanticsNode _getPasswordNode(WidgetTester tester) {
  final finder = _findEditableText();

  expect(finder, findsOneWidget);

  return tester.getSemantics(finder);
}

// Mengambil semantic node tombol visibilitas
SemanticsNode _getVisibilityNode(WidgetTester tester) {
  final finder = _findVisibilityButton();

  expect(finder, findsOneWidget);

  return tester.getSemantics(finder);
}

// Mengambil semantic data password field
SemanticsData _getPasswordData(WidgetTester tester) {
  return _getPasswordNode(tester).getSemanticsData();
}

// Mengambil semantic data tombol visibilitas
SemanticsData _getVisibilityData(WidgetTester tester) {
  return _getVisibilityNode(tester).getSemanticsData();
}

// Menyeragamkan teks untuk pemeriksaan semantics
String _normalizeText(String value) {
  return value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}

// Memeriksa semantic role dan label password
void _expectPasswordRole(WidgetTester tester) {
  final data = _getPasswordData(tester);

  expect(
    data.flagsCollection.isTextField,
    isTrue,
    reason: 'Password harus memiliki text field role.',
  );

  expect(
    data.flagsCollection.isMultiline,
    isFalse,
    reason: 'Password harus menggunakan single line.',
  );

  final normalizedLabel = _normalizeText(data.label);

  final pattern = RegExp(
    r'(^|[^a-z0-9])' +
        RegExp.escape(_normalizeText(_passwordLabel)) +
        r'($|[^a-z0-9])',
  );

  expect(
    pattern.allMatches(normalizedLabel).length,
    1,
    reason: 'Label password harus tersedia tepat satu kali.',
  );
}

// Memeriksa status visibilitas password
void _expectObscuredState(WidgetTester tester, bool expected) {
  final data = _getPasswordData(tester);

  expect(
    data.flagsCollection.isObscured,
    expected,
    reason: 'Semantic obscured state harus sesuai.',
  );

  expect(
    _getEditableText(tester).obscureText,
    expected,
    reason: 'Status widget harus sesuai semantic state.',
  );
}

// Memeriksa perlindungan nilai password
void _expectProtectedPassword(
  WidgetTester tester,
  TextEditingController controller,
) {
  final data = _getPasswordData(tester);

  _expectObscuredState(tester, true);

  expect(
    data.value,
    isNot(contains(controller.text)),
    reason: 'Password tersembunyi tidak boleh terekspos.',
  );

  expect(
    data.label,
    isNot(contains(controller.text)),
    reason: 'Label tidak boleh mengandung password asli.',
  );

  expect(
    data.hint,
    isNot(contains(controller.text)),
    reason: 'Hint tidak boleh mengandung password asli.',
  );

  expect(
    data.tooltip,
    isNot(contains(controller.text)),
    reason: 'Tooltip tidak boleh mengandung password asli.',
  );
}

// Memeriksa label dan role tombol visibilitas
void _expectVisibilityLabel(WidgetTester tester, String expectedLabel) {
  final data = _getVisibilityData(tester);

  final accessibleText = _normalizeText('${data.label} ${data.tooltip}');

  final oppositeLabel = expectedLabel == _showPasswordLabel
      ? _hidePasswordLabel
      : _showPasswordLabel;

  expect(
    accessibleText,
    contains(_normalizeText(expectedLabel)),
    reason: 'Tombol harus memiliki accessible action label.',
  );

  expect(
    accessibleText,
    isNot(contains(_normalizeText(oppositeLabel))),
    reason: 'Label aksi sebelumnya tidak boleh tertinggal.',
  );

  expect(
    data.flagsCollection.isButton,
    isTrue,
    reason: 'Tombol visibilitas harus memiliki button role.',
  );

  expect(find.byTooltip(expectedLabel), findsOneWidget);

  expect(find.byTooltip(oppositeLabel), findsNothing);
}

// Memeriksa status enabled dan tap action tombol
void _expectVisibilityEnabled(WidgetTester tester, bool expected) {
  final data = _getVisibilityData(tester);

  final enabled = data.flagsCollection.isEnabled.toBoolOrNull();

  expect(enabled, isNotNull, reason: 'Tombol harus menyediakan enabled state.');

  expect(enabled, expected);

  expect(
    data.hasAction(SemanticsAction.tap),
    expected,
    reason: 'Tap action harus mengikuti enabled state.',
  );

  final button = tester.widget<IconButton>(_findVisibilityButton());

  expect(button.onPressed != null, expected);
}

// Menjalankan toggle melalui semantic action
Future<void> _performVisibilityTap(WidgetTester tester) async {
  final node = _getVisibilityNode(tester);
  final data = node.getSemanticsData();

  expect(
    data.hasAction(SemanticsAction.tap),
    isTrue,
    reason: 'Semantic tap action harus tersedia.',
  );

  final owner = node.owner;

  expect(owner, isNotNull);

  owner!.performAction(node.id, SemanticsAction.tap);

  await _finishAnimation(tester);
}

// Memeriksa nilai controller dan editable text
void _expectPasswordPreserved(
  WidgetTester tester,
  TextEditingController controller,
) {
  expect(controller.text, _dummyPassword);

  expect(_getEditableText(tester).controller.text, _dummyPassword);
}

// Memeriksa semantic value saat password terlihat
void _expectVisiblePassword(
  WidgetTester tester,
  TextEditingController controller,
) {
  _expectObscuredState(tester, false);

  expect(
    _getPasswordData(tester).value,
    controller.text,
    reason: 'Semantic value harus sesuai password visible.',
  );
}

// Menampilkan diagnostik tanpa mencetak nilai password
void _printPasswordSemantics(
  WidgetTester tester,
  String modeName,
  String scenario,
) {
  final data = _getPasswordData(tester);
  final flags = data.flagsCollection;

  final buttonData = _getVisibilityData(tester);
  final buttonFlags = buttonData.flagsCollection;

  debugPrint('$modeName - $scenario');

  debugPrint('Password Text Field Role: ${flags.isTextField}');

  debugPrint('Password Obscured: ${flags.isObscured}');

  debugPrint(
    'Password Enabled: '
    '${flags.isEnabled.toBoolOrNull()}',
  );

  debugPrint('Password Read Only: ${flags.isReadOnly}');

  debugPrint('Password Multiline: ${flags.isMultiline}');

  debugPrint(
    'Password Set Text Action: '
    '${data.hasAction(SemanticsAction.setText)}',
  );

  debugPrint('Password Semantic Value Length: ${data.value.length}');

  debugPrint('Visibility Label: ${buttonData.label}');

  debugPrint('Visibility Tooltip: ${buttonData.tooltip}');

  debugPrint('Visibility Button Role: ${buttonFlags.isButton}');

  debugPrint(
    'Visibility Enabled: '
    '${buttonFlags.isEnabled.toBoolOrNull()}',
  );

  debugPrint(
    'Visibility Tap Action: '
    '${buttonData.hasAction(SemanticsAction.tap)}',
  );

  final size = tester.getSize(_findVisibilityButton());

  debugPrint(
    'Visibility Button Size: '
    '${size.width} x ${size.height} dp',
  );
}

// Memastikan tidak ada rendering exception
void _expectNoException(WidgetTester tester) {
  expect(tester.takeException(), isNull);
}

void main() {
  group('SEM-04 Password Visibility Semantics', () {
    for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
      final modeName = themeMode == ThemeMode.light
          ? 'Light Mode'
          : 'Dark Mode';

      // PWD-01: Semantic role password field
      testWidgets('PWD-01 Password Text Field Role - $modeName', (
        tester,
      ) async {
        final controller = await _pumpPasswordField(
          tester,
          themeMode: themeMode,
        );

        _printPasswordSemantics(tester, modeName, 'Password Text Field Role');

        _expectPasswordRole(tester);

        final data = _getPasswordData(tester);

        expect(data.flagsCollection.isEnabled.toBoolOrNull(), isTrue);

        expect(data.flagsCollection.isReadOnly, isFalse);

        expect(_getEditableText(tester).maxLines, 1);

        _expectPasswordPreserved(tester, controller);
        _expectNoException(tester);

        debugPrint('$modeName - Password Role: PASS');
        debugPrint('$modeName - Accessible Label: PASS');
        debugPrint('$modeName - Single Line: PASS');
      });

      // PWD-02: Perlindungan semantic value password
      testWidgets('PWD-02 Obscured Semantic State - $modeName', (tester) async {
        final controller = await _pumpPasswordField(
          tester,
          themeMode: themeMode,
        );

        _printPasswordSemantics(tester, modeName, 'Obscured Password');

        _expectProtectedPassword(tester, controller);

        // Memastikan perlindungan tetap aktif saat fokus
        _getEditableText(tester).focusNode.requestFocus();

        await _finishAnimation(tester);

        expect(_getEditableText(tester).focusNode.hasFocus, isTrue);

        _expectProtectedPassword(tester, controller);
        _expectPasswordPreserved(tester, controller);
        _expectNoException(tester);

        debugPrint('$modeName - Obscured Flag: PASS');
        debugPrint('$modeName - Password Protection: PASS');
        debugPrint('$modeName - Focused Protection: PASS');
      });

      // PWD-03: Label aksi tampilkan password
      testWidgets('PWD-03 Show Password Label - $modeName', (tester) async {
        await _pumpPasswordField(tester, themeMode: themeMode);

        _printPasswordSemantics(tester, modeName, 'Show Password Action');

        _expectObscuredState(tester, true);

        _expectVisibilityLabel(tester, _showPasswordLabel);

        _expectVisibilityEnabled(tester, true);
        _expectNoException(tester);

        debugPrint('$modeName - Show Label: PASS');
        debugPrint('$modeName - Button Role: PASS');
      });

      // PWD-04: Label aksi sembunyikan password
      testWidgets('PWD-04 Hide Password Label - $modeName', (tester) async {
        final controller = await _pumpPasswordField(
          tester,
          themeMode: themeMode,
        );

        await tester.tap(_findVisibilityButton());

        await _finishAnimation(tester);

        _printPasswordSemantics(tester, modeName, 'Hide Password Action');

        _expectVisiblePassword(tester, controller);

        _expectVisibilityLabel(tester, _hidePasswordLabel);

        _expectVisibilityEnabled(tester, true);
        _expectNoException(tester);

        debugPrint('$modeName - Hide Label: PASS');
        debugPrint('$modeName - Visible State: PASS');
      });

      // PWD-05: Toggle melalui semantic tap action
      testWidgets('PWD-05 Visibility Semantic Tap - $modeName', (tester) async {
        final controller = await _pumpPasswordField(
          tester,
          themeMode: themeMode,
        );

        _expectVisibilityEnabled(tester, true);
        _expectProtectedPassword(tester, controller);

        await _performVisibilityTap(tester);

        _expectVisiblePassword(tester, controller);

        debugPrint('$modeName - Semantic Show: PASS');

        await _performVisibilityTap(tester);

        _expectProtectedPassword(tester, controller);
        _expectPasswordPreserved(tester, controller);
        _expectNoException(tester);

        debugPrint('$modeName - Semantic Hide: PASS');
        debugPrint('$modeName - Semantic Tap: 2/2 PASS');
      });

      // PWD-06: Perubahan label setelah toggle
      testWidgets('PWD-06 Dynamic Label Update - $modeName', (tester) async {
        await _pumpPasswordField(tester, themeMode: themeMode);

        _expectVisibilityLabel(tester, _showPasswordLabel);

        _printPasswordSemantics(tester, modeName, 'Initial Hidden State');

        await _performVisibilityTap(tester);

        _expectVisibilityLabel(tester, _hidePasswordLabel);

        _expectObscuredState(tester, false);

        _printPasswordSemantics(tester, modeName, 'Updated Visible State');

        await _performVisibilityTap(tester);

        _expectVisibilityLabel(tester, _showPasswordLabel);

        _expectObscuredState(tester, true);

        _printPasswordSemantics(tester, modeName, 'Recovered Hidden State');

        _expectNoException(tester);

        debugPrint('$modeName - Dynamic Label States: 3/3 PASS');
      });

      // PWD-07: Menjaga nilai password saat toggle
      testWidgets('PWD-07 Password Value Preservation - $modeName', (
        tester,
      ) async {
        final changedValues = <String>[];

        final controller = await _pumpPasswordField(
          tester,
          themeMode: themeMode,
          onChanged: changedValues.add,
        );

        _expectPasswordPreserved(tester, controller);

        await _performVisibilityTap(tester);

        _expectPasswordPreserved(tester, controller);
        _expectVisiblePassword(tester, controller);

        await _performVisibilityTap(tester);

        _expectPasswordPreserved(tester, controller);
        _expectProtectedPassword(tester, controller);

        expect(
          changedValues,
          isEmpty,
          reason: 'Toggle tidak boleh memicu perubahan teks.',
        );

        _expectNoException(tester);

        debugPrint('$modeName - Controller Value: PASS');
        debugPrint('$modeName - Editable Value: PASS');
        debugPrint('$modeName - Change Callback: 0 calls');
      });

      // PWD-08: Menguji toggle semantics berulang
      testWidgets('PWD-08 Repeated Visibility Transitions - $modeName', (
        tester,
      ) async {
        final controller = await _pumpPasswordField(
          tester,
          themeMode: themeMode,
        );

        for (int attempt = 1; attempt <= 10; attempt++) {
          await _performVisibilityTap(tester);

          final expectedObscured = attempt.isEven;

          _expectObscuredState(tester, expectedObscured);

          _expectVisibilityLabel(
            tester,
            expectedObscured ? _showPasswordLabel : _hidePasswordLabel,
          );

          if (expectedObscured) {
            _expectProtectedPassword(tester, controller);
          } else {
            _expectVisiblePassword(tester, controller);
          }

          _expectPasswordPreserved(tester, controller);

          debugPrint('$modeName - Semantic Toggle $attempt/10: PASS');
        }

        _expectProtectedPassword(tester, controller);
        _expectNoException(tester);

        debugPrint('$modeName - Repeated Transitions: 10/10 PASS');
      });

      // PWD-09: Perlindungan password disabled
      testWidgets('PWD-09 Disabled Visibility Protection - $modeName', (
        tester,
      ) async {
        final changedValues = <String>[];

        final controller = await _pumpPasswordField(
          tester,
          themeMode: themeMode,
          enabled: false,
          onChanged: changedValues.add,
        );

        _printPasswordSemantics(tester, modeName, 'Disabled Password');

        final data = _getPasswordData(tester);

        expect(data.flagsCollection.isEnabled.toBoolOrNull(), isFalse);

        expect(data.hasAction(SemanticsAction.setText), isFalse);

        _expectVisibilityEnabled(tester, false);

        _expectProtectedPassword(tester, controller);

        // Memastikan sentuhan tidak mengubah visibilitas
        for (int attempt = 1; attempt <= 5; attempt++) {
          await tester.tap(_findVisibilityButton());

          await _finishAnimation(tester);

          _expectProtectedPassword(tester, controller);
          _expectPasswordPreserved(tester, controller);

          debugPrint('$modeName - Disabled Attempt $attempt/5: BLOCKED');
        }

        expect(changedValues, isEmpty);

        _expectVisibilityEnabled(tester, false);
        _expectNoException(tester);

        debugPrint('$modeName - Disabled Semantic Tap: UNAVAILABLE');

        debugPrint('$modeName - Disabled Protection: 5/5 BLOCKED');
      });

      // PWD-10: Password read-only tetap dapat ditampilkan
      testWidgets('PWD-10 Read-only Password Behavior - $modeName', (
        tester,
      ) async {
        final changedValues = <String>[];

        final controller = await _pumpPasswordField(
          tester,
          themeMode: themeMode,
          readOnly: true,
          onChanged: changedValues.add,
        );

        _printPasswordSemantics(tester, modeName, 'Read-only Password');

        expect(_getPasswordData(tester).flagsCollection.isReadOnly, isTrue);

        expect(_getEditableText(tester).readOnly, isTrue);

        // Memastikan pengubahan teks tidak tersedia saat fokus
        _getEditableText(tester).focusNode.requestFocus();

        await _finishAnimation(tester);

        expect(_getEditableText(tester).focusNode.hasFocus, isTrue);

        expect(
          _getPasswordData(tester).hasAction(SemanticsAction.setText),
          isFalse,
        );

        _expectVisibilityEnabled(tester, true);
        _expectProtectedPassword(tester, controller);

        await _performVisibilityTap(tester);

        _expectVisiblePassword(tester, controller);

        expect(_getPasswordData(tester).flagsCollection.isReadOnly, isTrue);

        expect(
          _getPasswordData(tester).hasAction(SemanticsAction.setText),
          isFalse,
        );

        await _performVisibilityTap(tester);

        _expectProtectedPassword(tester, controller);
        _expectPasswordPreserved(tester, controller);

        expect(changedValues, isEmpty);

        _expectNoException(tester);

        debugPrint('$modeName - Read-only State: PASS');
        debugPrint('$modeName - Set Text: UNAVAILABLE');
        debugPrint('$modeName - Read-only Toggle: 2/2 PASS');
        debugPrint('$modeName - Value Preservation: PASS');
      });
    }
  });
}
