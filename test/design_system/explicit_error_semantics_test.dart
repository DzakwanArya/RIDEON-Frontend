import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rideon/core/theme/app_theme.dart';
import 'package:rideon/shared/widgets/app_text_field.dart';

const _fieldLabel = 'Email Driver';
const _initialEmail = 'driver@example.com';

const _externalError = 'Email sudah digunakan';
const _replacementError = 'Email tidak dapat digunakan';
const _localError = 'Format email tidak valid';

// Mengumpulkan seluruh semantic node
List<SemanticsNode> _collectNodes(SemanticsNode root) {
  final nodes = <SemanticsNode>[root];

  root.visitChildren((child) {
    nodes.addAll(_collectNodes(child));
    return true;
  });

  return nodes;
}

// Mengambil semantic tree halaman
List<SemanticsNode> _pageNodes(WidgetTester tester) {
  var node = tester.getSemantics(find.byType(Scaffold));

  while (node.parent is SemanticsNode) {
    node = node.parent!;
  }

  return _collectNodes(node);
}

// Mencari node semantic input email
SemanticsNode _emailNode(WidgetTester tester) {
  final nodes = _pageNodes(tester).where((node) {
    final data = node.getSemanticsData();

    return data.flagsCollection.isTextField && data.label.contains(_fieldLabel);
  }).toList();

  expect(nodes, hasLength(1), reason: 'Semantic node input email harus unik.');

  return nodes.single;
}

// Memeriksa status form dan semantic input
void _expectValidation(
  WidgetTester tester, {
  required bool invalid,
  required String? error,
  required String expectedValue,
}) {
  final node = _emailNode(tester);
  final data = node.getSemanticsData();

  final fieldState = tester.state<FormFieldState<String>>(
    find.byType(TextFormField),
  );

  final expectedResult = invalid
      ? SemanticsValidationResult.invalid
      : SemanticsValidationResult.valid;

  expect(data.flagsCollection.isTextField, isTrue);
  expect(data.flagsCollection.isEnabled.toBoolOrNull(), isTrue);
  expect(data.value, expectedValue);
  expect(data.validationResult, expectedResult);

  expect(fieldState.hasError, invalid);
  expect(fieldState.errorText, error);

  if (error != null) {
    expect(data.hint, contains(error));
    expect(find.text(error), findsOneWidget);
  } else {
    expect(data.hint, isEmpty);
  }

  debugPrint('Semantic node ID: ${node.id}');
  debugPrint('Label: ${data.label}');
  debugPrint('Value: ${data.value}');
  debugPrint('Hint: ${data.hint}');
  debugPrint('Text field role: ${data.flagsCollection.isTextField}');
  debugPrint('Validation result: ${data.validationResult}');
  debugPrint('FormField hasError: ${fieldState.hasError}');
  debugPrint('FormField errorText: ${fieldState.errorText}');
  debugPrint('Validation verification: PASS');
}

// Memastikan pesan error lama sudah dihapus
void _expectNoError(WidgetTester tester, String message) {
  final content = _pageNodes(tester)
      .map((node) {
        final data = node.getSemanticsData();

        return '${data.label} ${data.hint} ${data.value}';
      })
      .join(' ');

  expect(
    content,
    isNot(contains(message)),
    reason: 'Pesan error lama masih tersedia: $message',
  );

  expect(find.text(message), findsNothing);

  debugPrint('Stale error exclusion: $message — PASS');
}

// Menyelesaikan perubahan animasi input
Future<void> _finishAnimation(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump();
}

void main() {
  for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
    final themeName = themeMode == ThemeMode.light ? 'Light Mode' : 'Dark Mode';

    group('SEM-07 Explicit Error Semantics $themeName', () {
      testWidgets('EXE-01 Explicit error validation and recovery', (
        tester,
      ) async {
        final semanticsHandle = tester.ensureSemantics();

        final formKey = GlobalKey<FormState>();

        final controller = TextEditingController(text: _initialEmail);

        String? externalError = _externalError;

        late StateSetter updateState;

        try {
          // Menampilkan form menggunakan tema RIDEON
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: themeMode,
              home: Scaffold(
                body: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: formKey,
                      child: StatefulBuilder(
                        builder: (context, setState) {
                          updateState = setState;

                          return AppTextField(
                            label: _fieldLabel,
                            controller: controller,
                            keyboardType: TextInputType.emailAddress,
                            errorText: externalError,

                            // Validator lokal untuk memeriksa format email
                            validator: (value) {
                              final email = value?.trim() ?? '';

                              final emailRegex = RegExp(
                                r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                              );

                              if (!emailRegex.hasMatch(email)) {
                                return _localError;
                              }

                              return null;
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );

          await _finishAnimation(tester);

          final context = tester.element(find.byType(Scaffold));

          expect(
            Theme.of(context).brightness,
            themeMode == ThemeMode.dark ? Brightness.dark : Brightness.light,
          );

          // Memastikan error eksternal menghasilkan status invalid
          debugPrint('===== $themeName: EXTERNAL ERROR =====');

          _expectValidation(
            tester,
            invalid: true,
            error: _externalError,
            expectedValue: _initialEmail,
          );

          expect(formKey.currentState!.validate(), isFalse);

          await _finishAnimation(tester);

          debugPrint('External error invalid state: PASS');
          debugPrint('Form validation rejected: PASS');

          // Memperbarui pesan error eksternal
          debugPrint('===== ERROR REPLACEMENT =====');

          updateState(() {
            externalError = _replacementError;
          });

          await _finishAnimation(tester);

          _expectValidation(
            tester,
            invalid: true,
            error: _replacementError,
            expectedValue: _initialEmail,
          );

          _expectNoError(tester, _externalError);

          debugPrint('Dynamic external error update: PASS');

          // Menghapus error eksternal
          debugPrint('===== EXTERNAL ERROR RECOVERY =====');

          updateState(() {
            externalError = null;
          });

          await _finishAnimation(tester);

          expect(formKey.currentState!.validate(), isTrue);

          await _finishAnimation(tester);

          _expectValidation(
            tester,
            invalid: false,
            error: null,
            expectedValue: _initialEmail,
          );

          _expectNoError(tester, _externalError);
          _expectNoError(tester, _replacementError);

          debugPrint('External error recovery: PASS');

          // Memastikan validator lokal kembali berfungsi
          debugPrint('===== LOCAL VALIDATOR RECOVERY =====');

          await tester.enterText(find.byType(TextFormField), 'driver123');

          expect(formKey.currentState!.validate(), isFalse);

          await _finishAnimation(tester);

          _expectValidation(
            tester,
            invalid: true,
            error: _localError,
            expectedValue: 'driver123',
          );

          debugPrint('Local validator restored: PASS');

          // Memperbaiki nilai input
          await tester.enterText(find.byType(TextFormField), _initialEmail);

          expect(formKey.currentState!.validate(), isTrue);

          await _finishAnimation(tester);

          _expectValidation(
            tester,
            invalid: false,
            error: null,
            expectedValue: _initialEmail,
          );

          _expectNoError(tester, _localError);

          debugPrint('Final validation recovery: PASS');

          expect(tester.takeException(), isNull);

          debugPrint('$themeName EXE-01 Explicit Error Semantics: PASS');
        } finally {
          // Membersihkan widget dan resource pengujian
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump();

          controller.dispose();
          semanticsHandle.dispose();
        }
      });
    });
  }
}
