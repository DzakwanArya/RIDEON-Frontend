import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rideon/core/theme/app_theme.dart';
import 'package:rideon/shared/widgets/app_button.dart';
import 'package:rideon/shared/widgets/app_text_field.dart';

// Konfigurasi pengujian text scaling.
const double _textScale = 2.0;
const double _minimumTouchTarget = 48.0;
const Size _screenSize = Size(430, 932);

const String _driverName = 'Driver RIDEON';
const String _updatedDriverName = 'Driver Baru RIDEON';
const String _password = 'Rideon123';
const String _errorMessage = 'Format email tidak valid.';

const String _multilineText =
    'Pendapatan hari ini berasal dari pesanan ShopeeFood '
    'dan GoFood serta tambahan tip dari customer RIDEON.';

// Menyiapkan widget dengan text scaling 200%.
Future<void> _pumpScaledComponent(
  WidgetTester tester, {
  required Widget child,
  required ThemeMode themeMode,
}) async {
  await tester.binding.setSurfaceSize(_screenSize);

  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.binding.setSurfaceSize(null);
  });

  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(_textScale)),
          child: child!,
        );
      },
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

  await tester.pump();
}

// Menyelesaikan animasi tanpa menunggu spinner berhenti.
Future<void> _finishAnimation(WidgetTester tester) async {
  await tester.pump();

  for (var frame = 0; frame < 5; frame++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

// Memastikan tidak terdapat rendering exception.
void _expectNoRenderingException(WidgetTester tester) {
  expect(
    tester.takeException(),
    isNull,
    reason: 'Tidak boleh terdapat rendering exception.',
  );
}

// Memastikan widget menerima text scaling 200%.
void _expectTextScale(WidgetTester tester, Finder finder) {
  expect(finder, findsOneWidget);

  final context = tester.element(finder);
  final scaler = MediaQuery.textScalerOf(context);

  expect(scaler.scale(12), closeTo(24, 0.001));
  expect(scaler.scale(14), closeTo(28, 0.001));
  expect(scaler.scale(16), closeTo(32, 0.001));
  expect(scaler.scale(24), closeTo(48, 0.001));
}

// Memeriksa rendering paragraf dan batas jumlah baris.
void _expectReadableText(WidgetTester tester, String label) {
  final textFinder = find.text(label);

  expect(textFinder, findsOneWidget);
  _expectTextScale(tester, textFinder);

  final paragraphFinder = find.descendant(
    of: textFinder,
    matching: find.byType(RichText),
  );

  expect(paragraphFinder, findsOneWidget);

  final paragraph = tester.renderObject<RenderParagraph>(paragraphFinder);

  expect(paragraph.textScaler.scale(14), closeTo(28, 0.001));

  expect(
    paragraph.didExceedMaxLines,
    isFalse,
    reason: 'Teks "$label" tidak boleh melebihi batas baris.',
  );

  expect(paragraph.size.width, greaterThan(0));
  expect(paragraph.size.height, greaterThan(0));
}

// Mencari Material button di dalam AppButton.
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

// Memastikan ukuran minimum area interaksi.
void _expectMinimumTouchTarget(
  WidgetTester tester,
  Finder finder,
  String description,
) {
  expect(finder, findsOneWidget);

  final size = tester.getSize(finder);

  expect(
    size.width,
    greaterThanOrEqualTo(_minimumTouchTarget),
    reason: '$description memiliki lebar kurang dari 48 dp.',
  );

  expect(
    size.height,
    greaterThanOrEqualTo(_minimumTouchTarget),
    reason: '$description memiliki tinggi kurang dari 48 dp.',
  );

  debugPrint(
    '$description: '
    '${size.width.toStringAsFixed(1)} x '
    '${size.height.toStringAsFixed(1)} dp',
  );
}

// Mencetak hasil pengukuran komponen.
void _printComponentSize(
  WidgetTester tester,
  Finder finder,
  String description,
) {
  expect(finder, findsOneWidget);

  final size = tester.getSize(finder);

  expect(size.width, greaterThan(0));
  expect(size.height, greaterThan(0));

  debugPrint(
    '$description: '
    '${size.width.toStringAsFixed(1)} x '
    '${size.height.toStringAsFixed(1)} dp',
  );
}

// Membersihkan controller setelah widget dilepas.
void _registerControllerCleanup(
  WidgetTester tester,
  TextEditingController controller, {
  FocusNode? focusNode,
}) {
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
    focusNode?.dispose();
  });
}

// Data skenario untuk seluruh varian button aktif.
class _ButtonScenario {
  final String id;
  final String name;
  final String label;
  final AppButtonVariant variant;
  final IconData icon;

  const _ButtonScenario({
    required this.id,
    required this.name,
    required this.label,
    required this.variant,
    required this.icon,
  });
}

const List<_ButtonScenario> _buttonScenarios = [
  _ButtonScenario(
    id: 'SCL-25',
    name: 'Primary Button',
    label: 'Tambah Pendapatan',
    variant: AppButtonVariant.primary,
    icon: Icons.add,
  ),
  _ButtonScenario(
    id: 'SCL-26',
    name: 'Secondary Button',
    label: 'Lihat Laporan',
    variant: AppButtonVariant.secondary,
    icon: Icons.bar_chart,
  ),
  _ButtonScenario(
    id: 'SCL-27',
    name: 'Outlined Button',
    label: 'Batalkan Transaksi',
    variant: AppButtonVariant.outlined,
    icon: Icons.close,
  ),
  _ButtonScenario(
    id: 'SCL-28',
    name: 'Text Button',
    label: 'Lihat Detail',
    variant: AppButtonVariant.text,
    icon: Icons.info_outline,
  ),
  _ButtonScenario(
    id: 'SCL-29',
    name: 'Danger Button',
    label: 'Hapus Data',
    variant: AppButtonVariant.danger,
    icon: Icons.delete_outline,
  ),
];

void main() {
  group('TXT-05 Button & Input Accessibility', () {
    // Menjalankan seluruh skenario pada kedua tema.
    for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
      final themeName = themeMode == ThemeMode.light
          ? 'Light Mode'
          : 'Dark Mode';

      // SCL-25 sampai SCL-29: varian button aktif.
      for (final scenario in _buttonScenarios) {
        testWidgets('${scenario.id} ${scenario.name} - $themeName', (
          tester,
        ) async {
          var callbackCount = 0;

          await _pumpScaledComponent(
            tester,
            themeMode: themeMode,
            child: AppButton(
              label: scenario.label,
              icon: scenario.icon,
              variant: scenario.variant,
              fullWidth: true,
              onPressed: () {
                callbackCount++;
              },
            ),
          );

          final buttonFinder = _findMaterialButton();

          _expectTextScale(tester, buttonFinder);
          _expectReadableText(tester, scenario.label);

          _expectMinimumTouchTarget(
            tester,
            buttonFinder,
            '$themeName - ${scenario.name}',
          );

          final button = tester.widget<ButtonStyleButton>(buttonFinder);

          expect(button.onPressed, isNotNull);
          expect(callbackCount, 0);

          // Memastikan callback berjalan tepat satu kali.
          await tester.tap(buttonFinder);
          await _finishAnimation(tester);

          expect(callbackCount, 1);

          await tester.tap(buttonFinder);
          await _finishAnimation(tester);

          expect(callbackCount, 2);

          _expectNoRenderingException(tester);

          debugPrint('$themeName - ${scenario.name} Label: PASS');

          debugPrint('$themeName - ${scenario.name} Callback: 2/2 PASS');
        });
      }

      // SCL-30: button disabled tidak menjalankan callback.
      testWidgets('SCL-30 Disabled Button - $themeName', (tester) async {
        var callbackCount = 0;

        await _pumpScaledComponent(
          tester,
          themeMode: themeMode,
          child: AppButton(
            label: 'Tidak Tersedia',
            icon: Icons.block,
            isDisabled: true,
            fullWidth: true,
            onPressed: () {
              callbackCount++;
            },
          ),
        );

        final buttonFinder = _findMaterialButton();

        _expectTextScale(tester, buttonFinder);
        _expectReadableText(tester, 'Tidak Tersedia');

        _expectMinimumTouchTarget(
          tester,
          buttonFinder,
          '$themeName - Disabled Button',
        );

        final button = tester.widget<ButtonStyleButton>(buttonFinder);

        expect(button.onPressed, isNull);

        for (var attempt = 0; attempt < 5; attempt++) {
          await tester.tapAt(tester.getCenter(buttonFinder));

          await tester.pump(const Duration(milliseconds: 100));
        }

        expect(callbackCount, 0);
        _expectNoRenderingException(tester);

        debugPrint('$themeName - Disabled Button Label: PASS');

        debugPrint('$themeName - Disabled Button: 5/5 BLOCKED');
      });

      // SCL-31: loading button melindungi interaksi.
      testWidgets('SCL-31 Loading Button - $themeName', (tester) async {
        var callbackCount = 0;

        await _pumpScaledComponent(
          tester,
          themeMode: themeMode,
          child: AppButton(
            label: 'Simpan Pendapatan',
            loadingLabel: 'Memproses...',
            isLoading: true,
            fullWidth: true,
            onPressed: () {
              callbackCount++;
            },
          ),
        );

        final buttonFinder = _findMaterialButton();

        _expectTextScale(tester, buttonFinder);
        _expectReadableText(tester, 'Memproses...');

        expect(find.text('Simpan Pendapatan'), findsNothing);

        expect(
          find.descendant(
            of: find.byType(AppButton),
            matching: find.byType(CircularProgressIndicator),
          ),
          findsOneWidget,
        );

        _expectMinimumTouchTarget(
          tester,
          buttonFinder,
          '$themeName - Loading Button',
        );

        final button = tester.widget<ButtonStyleButton>(buttonFinder);

        expect(button.onPressed, isNull);

        for (var attempt = 0; attempt < 5; attempt++) {
          await tester.tapAt(tester.getCenter(buttonFinder));

          await tester.pump(const Duration(milliseconds: 100));
        }

        expect(callbackCount, 0);
        _expectNoRenderingException(tester);

        debugPrint('$themeName - Loading Label: PASS');

        debugPrint('$themeName - Loading Indicator: PASS');

        debugPrint('$themeName - Loading Button: 5/5 BLOCKED');
      });

      // SCL-32: input menerima fokus dan perubahan nilai.
      testWidgets('SCL-32 Text Input - $themeName', (tester) async {
        final controller = TextEditingController();
        final focusNode = FocusNode();

        var changeCount = 0;

        _registerControllerCleanup(tester, controller, focusNode: focusNode);

        await _pumpScaledComponent(
          tester,
          themeMode: themeMode,
          child: AppTextField(
            controller: controller,
            focusNode: focusNode,
            label: 'Nama Driver',
            hint: 'Masukkan nama driver',
            prefixIcon: Icons.person_outline,
            onChanged: (value) {
              changeCount++;
            },
          ),
        );

        final editableFinder = _findEditableText();

        _expectTextScale(tester, editableFinder);
        _expectReadableText(tester, 'Nama Driver');

        _expectMinimumTouchTarget(
          tester,
          find.byType(AppTextField),
          '$themeName - Text Input',
        );

        await tester.tap(editableFinder);
        await _finishAnimation(tester);

        expect(focusNode.hasFocus, isTrue);

        await tester.enterText(editableFinder, _driverName);

        await tester.pump();

        expect(controller.text, _driverName);

        await tester.enterText(editableFinder, _updatedDriverName);

        await tester.pump();

        expect(controller.text, _updatedDriverName);
        expect(changeCount, greaterThanOrEqualTo(2));

        final renderEditable = tester.renderObject<RenderEditable>(
          find.descendant(
            of: editableFinder,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is RenderObjectWidget &&
                  widget.runtimeType.toString() == '_Editable',
            ),
          ),
        );

        expect(renderEditable.textScaler.scale(14), closeTo(28, 0.001));

        focusNode.unfocus();
        await _finishAnimation(tester);

        _expectNoRenderingException(tester);

        debugPrint('$themeName - Text Input Focus: PASS');

        debugPrint('$themeName - Text Input Value Update: PASS');
      });

      // SCL-33: password visibility tetap dapat digunakan.
      testWidgets('SCL-33 Password Input - $themeName', (tester) async {
        final controller = TextEditingController(text: _password);

        _registerControllerCleanup(tester, controller);

        await _pumpScaledComponent(
          tester,
          themeMode: themeMode,
          child: AppTextField(
            controller: controller,
            label: 'Password',
            hint: 'Masukkan password',
            prefixIcon: Icons.lock_outline,
            isPassword: true,
          ),
        );

        final editableFinder = _findEditableText();

        final visibilityFinder = find.descendant(
          of: find.byType(AppTextField),
          matching: find.byType(IconButton),
        );

        _expectTextScale(tester, editableFinder);
        _expectReadableText(tester, 'Password');

        expect(tester.widget<EditableText>(editableFinder).obscureText, isTrue);

        _expectMinimumTouchTarget(
          tester,
          visibilityFinder,
          '$themeName - Password Visibility Button',
        );

        // Mengubah visibility tanpa mengubah nilai password.
        for (var attempt = 0; attempt < 4; attempt++) {
          await tester.tap(visibilityFinder);
          await _finishAnimation(tester);

          final editable = tester.widget<EditableText>(editableFinder);

          expect(editable.obscureText, attempt.isOdd);

          expect(controller.text, _password);

          _expectNoRenderingException(tester);
        }

        expect(tester.widget<EditableText>(editableFinder).obscureText, isTrue);

        debugPrint('$themeName - Password Visibility: 4/4 PASS');

        debugPrint('$themeName - Password State Preservation: PASS');
      });

      // SCL-34: pesan validasi tampil dan dapat dibersihkan.
      testWidgets('SCL-34 Validation Input - $themeName', (tester) async {
        final controller = TextEditingController();
        final formKey = GlobalKey<FormState>();

        _registerControllerCleanup(tester, controller);

        await _pumpScaledComponent(
          tester,
          themeMode: themeMode,
          child: Form(
            key: formKey,
            child: AppTextField(
              controller: controller,
              label: 'Email',
              hint: 'Masukkan email',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                final email = value ?? '';

                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                  return _errorMessage;
                }

                return null;
              },
            ),
          ),
        );

        final editableFinder = _findEditableText();

        _expectTextScale(tester, editableFinder);

        // Memasukkan email yang tidak valid.
        await tester.enterText(editableFinder, 'driver123');

        expect(formKey.currentState!.validate(), isFalse);

        await _finishAnimation(tester);

        _expectReadableText(tester, _errorMessage);

        _printComponentSize(
          tester,
          find.byType(AppTextField),
          '$themeName - Validation Input',
        );

        _expectNoRenderingException(tester);

        debugPrint('$themeName - Validation Error Rendering: PASS');

        // Memperbaiki email dan menjalankan validasi kembali.
        await tester.enterText(editableFinder, 'driver@example.com');

        expect(formKey.currentState!.validate(), isTrue);

        await _finishAnimation(tester);

        expect(find.text(_errorMessage), findsNothing);

        expect(controller.text, 'driver@example.com');

        _expectNoRenderingException(tester);

        debugPrint('$themeName - Validation Recovery: PASS');
      });

      // SCL-35: input disabled tidak menerima interaksi.
      testWidgets('SCL-35 Disabled Input - $themeName', (tester) async {
        final controller = TextEditingController(text: _driverName);

        final focusNode = FocusNode();

        var changeCount = 0;

        _registerControllerCleanup(tester, controller, focusNode: focusNode);

        await _pumpScaledComponent(
          tester,
          themeMode: themeMode,
          child: AppTextField(
            controller: controller,
            focusNode: focusNode,
            label: 'Nama Driver',
            prefixIcon: Icons.person_outline,
            enabled: false,
            onChanged: (value) {
              changeCount++;
            },
          ),
        );

        final editableFinder = _findEditableText();

        _expectTextScale(tester, editableFinder);
        _expectReadableText(tester, 'Nama Driver');

        final textFieldFinder = find.descendant(
          of: find.byType(AppTextField),
          matching: find.byType(TextField),
        );

        expect(textFieldFinder, findsOneWidget);

        expect(tester.widget<TextField>(textFieldFinder).enabled, isFalse);

        for (var attempt = 0; attempt < 5; attempt++) {
          await tester.tapAt(tester.getCenter(editableFinder));

          await tester.pump(const Duration(milliseconds: 100));
        }

        expect(focusNode.hasFocus, isFalse);
        expect(tester.testTextInput.isVisible, isFalse);
        expect(controller.text, _driverName);
        expect(changeCount, 0);

        _expectNoRenderingException(tester);

        debugPrint('$themeName - Disabled Input: 5/5 BLOCKED');

        debugPrint('$themeName - Disabled Input State: PASS');
      });

      // SCL-36: multiline input menangani teks panjang.
      testWidgets('SCL-36 Multiline Input - $themeName', (tester) async {
        final controller = TextEditingController();

        _registerControllerCleanup(tester, controller);

        await _pumpScaledComponent(
          tester,
          themeMode: themeMode,
          child: AppTextField(
            controller: controller,
            label: 'Catatan Pendapatan',
            hint: 'Masukkan catatan pendapatan',
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            maxLines: 5,
          ),
        );

        final editableFinder = _findEditableText();

        _expectTextScale(tester, editableFinder);
        _expectReadableText(tester, 'Catatan Pendapatan');

        await tester.tap(editableFinder);
        await _finishAnimation(tester);

        await tester.enterText(editableFinder, _multilineText);

        await tester.pump();

        expect(controller.text, _multilineText);

        final editable = tester.widget<EditableText>(editableFinder);

        expect(editable.maxLines, 5);

        // Memastikan teks membutuhkan lebih dari satu baris.
        final textPainter = TextPainter(
          text: TextSpan(text: controller.text, style: editable.style),
          textDirection: TextDirection.ltr,
          textScaler: TextScaler.linear(_textScale),
        );

        try {
          textPainter.layout(maxWidth: tester.getSize(editableFinder).width);

          final lineCount = textPainter.computeLineMetrics().length;

          expect(lineCount, greaterThan(1));

          debugPrint('$themeName - Multiline Text Lines: $lineCount');
        } finally {
          textPainter.dispose();
        }

        _printComponentSize(
          tester,
          find.byType(AppTextField),
          '$themeName - Multiline Input',
        );

        _expectNoRenderingException(tester);

        debugPrint('$themeName - Multiline Text Wrapping: PASS');

        debugPrint('$themeName - Multiline Value Preservation: PASS');
      });
    }
  });
}
