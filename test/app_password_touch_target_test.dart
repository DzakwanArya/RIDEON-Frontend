import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rideon/core/theme/app_theme.dart';
import 'package:rideon/shared/widgets/app_text_field.dart';

// Standar minimum area sentuh Android.
const double _minimumTouchTarget = 48.0;

// Jarak pengujian dari batas tombol.
const double _edgeInset = 4.0;

// Data password khusus pengujian.
const String _dummyPassword = 'Rideon123';

// Tooltip tombol password.
const String _showPasswordTooltip = 'Tampilkan password';
const String _hidePasswordTooltip = 'Sembunyikan password';

// Menyiapkan AppTextField dengan tema RIDEON.
Future<TextEditingController> _pumpPasswordField(
  WidgetTester tester, {
  required ThemeMode themeMode,
}) async {
  await tester.binding.setSurfaceSize(const Size(430, 932));

  final TextEditingController controller = TextEditingController(
    text: _dummyPassword,
  );

  // Membersihkan resource setelah pengujian.
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());

    controller.dispose();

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
          child: Center(
            child: SizedBox(
              width: 320,
              child: AppTextField(
                controller: controller,
                label: 'Password',
                hint: 'Masukkan password',
                prefixIcon: Icons.lock_outline,
                isPassword: true,
              ),
            ),
          ),
        ),
      ),
    ),
  );

  await tester.pump();

  return controller;
}

// Mencari tombol visibility di dalam AppTextField.
Finder _findVisibilityButton() {
  return find.descendant(
    of: find.byType(AppTextField),
    matching: find.byType(IconButton),
  );
}

// Mengambil widget input yang menyimpan obscureText.
EditableText _getEditableText(WidgetTester tester) {
  final Finder finder = find.descendant(
    of: find.byType(AppTextField),
    matching: find.byType(EditableText),
  );

  expect(finder, findsOneWidget);

  return tester.widget<EditableText>(finder);
}

// Memastikan ukuran tombol memenuhi standar minimum.
void _expectMinimumTouchTarget(
  WidgetTester tester,
  Finder finder, {
  required String componentName,
}) {
  expect(finder, findsOneWidget);

  final Size size = tester.getSize(finder);

  debugPrint(
    '$componentName: '
    '${size.width.toStringAsFixed(1)} x '
    '${size.height.toStringAsFixed(1)} dp',
  );

  expect(
    size.width,
    greaterThanOrEqualTo(_minimumTouchTarget),
    reason: '$componentName memiliki lebar kurang dari 48 dp.',
  );

  expect(
    size.height,
    greaterThanOrEqualTo(_minimumTouchTarget),
    reason: '$componentName memiliki tinggi kurang dari 48 dp.',
  );
}

// Menentukan lima titik sentuhan tombol.
Map<String, Offset> _getTouchPoints(Rect rect) {
  return {
    'Tengah': rect.center,
    'Atas': Offset(rect.center.dx, rect.top + _edgeInset),
    'Bawah': Offset(rect.center.dx, rect.bottom - _edgeInset),
    'Kiri': Offset(rect.left + _edgeInset, rect.center.dy),
    'Kanan': Offset(rect.right - _edgeInset, rect.center.dy),
  };
}

// Menyelesaikan animasi widget secara terbatas.
Future<void> _finishAnimation(WidgetTester tester) async {
  await tester.pump();

  for (int frame = 0; frame < 5; frame++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  group('TTV-03 Password Visibility Touch Target', () {
    for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
      final String themeName = themeMode == ThemeMode.light
          ? 'Light Mode'
          : 'Dark Mode';

      // Mengukur tombol saat password tersembunyi.
      testWidgets('Hidden password button memenuhi 48 dp '
          '- $themeName', (tester) async {
        await _pumpPasswordField(tester, themeMode: themeMode);

        expect(_getEditableText(tester).obscureText, isTrue);

        _expectMinimumTouchTarget(
          tester,
          _findVisibilityButton(),
          componentName: 'Hidden Password Button - $themeName',
        );
      });

      // Mengukur tombol saat password ditampilkan.
      testWidgets('Visible password button memenuhi 48 dp '
          '- $themeName', (tester) async {
        await _pumpPasswordField(tester, themeMode: themeMode);

        await tester.tap(_findVisibilityButton());

        await _finishAnimation(tester);

        expect(_getEditableText(tester).obscureText, isFalse);

        _expectMinimumTouchTarget(
          tester,
          _findVisibilityButton(),
          componentName: 'Visible Password Button - $themeName',
        );
      });

      // Memastikan toggle dan tooltip sesuai kondisi.
      testWidgets('Password toggle dan tooltip berfungsi '
          '- $themeName', (tester) async {
        await _pumpPasswordField(tester, themeMode: themeMode);

        expect(_getEditableText(tester).obscureText, isTrue);

        expect(find.byTooltip(_showPasswordTooltip), findsOneWidget);

        // Menampilkan password.
        await tester.tap(_findVisibilityButton());

        await _finishAnimation(tester);

        expect(_getEditableText(tester).obscureText, isFalse);

        expect(find.byTooltip(_hidePasswordTooltip), findsOneWidget);

        expect(find.byTooltip(_showPasswordTooltip), findsNothing);

        // Menyembunyikan kembali password.
        await tester.tap(_findVisibilityButton());

        await _finishAnimation(tester);

        expect(_getEditableText(tester).obscureText, isTrue);

        expect(find.byTooltip(_showPasswordTooltip), findsOneWidget);

        expect(find.byTooltip(_hidePasswordTooltip), findsNothing);
      });

      // Menguji lima titik sentuhan tombol password.
      testWidgets('Password button menerima lima titik sentuhan '
          '- $themeName', (tester) async {
        final TextEditingController controller = await _pumpPasswordField(
          tester,
          themeMode: themeMode,
        );

        final Finder button = _findVisibilityButton();

        expect(button, findsOneWidget);

        final Rect rect = tester.getRect(button);

        final Map<String, Offset> touchPoints = _getTouchPoints(rect);

        for (final entry in touchPoints.entries) {
          final bool previousObscureState = _getEditableText(tester)
              .obscureText;

          // Menjalankan toggle melalui koordinat.
          await tester.tapAt(entry.value);

          await _finishAnimation(tester);

          expect(
            _getEditableText(tester).obscureText,
            !previousObscureState,
            reason:
                'Sentuhan pada sisi ${entry.key} '
                'tidak mengubah visibility password.',
          );

          // Memastikan isi password tidak berubah.
          expect(controller.text, _dummyPassword);

          debugPrint(
            '$themeName - Password Button '
            '${entry.key}: PASS',
          );
        }

        // Lima toggle mengubah kondisi awal menjadi visible.
        expect(_getEditableText(tester).obscureText, isFalse);
      });

      // Memastikan password tetap utuh setelah toggle berulang.
      testWidgets('Password tetap utuh setelah sepuluh toggle '
          '- $themeName', (tester) async {
        final TextEditingController controller = await _pumpPasswordField(
          tester,
          themeMode: themeMode,
        );

        final Finder button = _findVisibilityButton();

        for (int index = 0; index < 10; index++) {
          final bool previousObscureState = _getEditableText(tester)
              .obscureText;

          await tester.tap(button);

          await _finishAnimation(tester);

          expect(_getEditableText(tester).obscureText, !previousObscureState);

          expect(controller.text, _dummyPassword);

          expect(_getEditableText(tester).controller.text, _dummyPassword);
        }

        // Sepuluh toggle mengembalikan kondisi awal.
        expect(_getEditableText(tester).obscureText, isTrue);

        expect(find.byTooltip(_showPasswordTooltip), findsOneWidget);

        debugPrint('$themeName - 10 repeated toggles: PASS');
      });
    }
  });
}
