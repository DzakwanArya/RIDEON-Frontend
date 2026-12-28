import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rideon/core/theme/app_theme.dart';
import 'package:rideon/shared/widgets/app_button.dart';

// Standar minimum area sentuh Android.
const double _minimumTouchTarget = 48.0;

// Jarak pengujian dari batas area tombol.
const double _edgeInset = 4.0;

// Menyiapkan widget dengan tema RIDEON.
Future<void> _pumpTouchTargetWidget(
  WidgetTester tester, {
  required Widget child,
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

// Mencari tombol Material di dalam AppButton.
Finder _findMaterialButton() {
  return find.descendant(
    of: find.byType(AppButton),
    matching: find.byWidgetPredicate((widget) => widget is ButtonStyleButton),
  );
}

// Memastikan ukuran widget memenuhi standar.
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

void main() {
  group('TTV-01 Primary Button Touch Target', () {
    for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
      final String themeName = themeMode == ThemeMode.light
          ? 'Light Mode'
          : 'Dark Mode';

      // Mengukur ukuran primary button full width.
      testWidgets('Primary full width memenuhi 48 dp - $themeName', (
        tester,
      ) async {
        await _pumpTouchTargetWidget(
          tester,
          themeMode: themeMode,
          child: AppButton(
            label: 'Tambah Pendapatan',
            icon: Icons.add,
            variant: AppButtonVariant.primary,
            fullWidth: true,
            onPressed: () {},
          ),
        );

        final Finder button = _findMaterialButton();

        _expectMinimumTouchTarget(
          tester,
          button,
          componentName: 'Primary Full Width - $themeName',
        );
      });

      // Mengukur ukuran primary button compact.
      testWidgets('Primary compact memenuhi 48 dp - $themeName', (
        tester,
      ) async {
        await _pumpTouchTargetWidget(
          tester,
          themeMode: themeMode,
          child: Center(
            child: AppButton(
              label: 'OK',
              variant: AppButtonVariant.primary,
              fullWidth: false,
              onPressed: () {},
            ),
          ),
        );

        final Finder button = _findMaterialButton();

        _expectMinimumTouchTarget(
          tester,
          button,
          componentName: 'Primary Compact - $themeName',
        );
      });

      // Menguji sentuhan pada tengah dan batas tombol.
      testWidgets('Primary button menerima sentuhan pada lima titik '
          '- $themeName', (tester) async {
        int tapCount = 0;

        await _pumpTouchTargetWidget(
          tester,
          themeMode: themeMode,
          child: AppButton(
            label: 'Simpan Pendapatan',
            icon: Icons.save_outlined,
            variant: AppButtonVariant.primary,
            fullWidth: true,
            onPressed: () {
              tapCount++;
            },
          ),
        );

        final Finder button = _findMaterialButton();

        expect(button, findsOneWidget);

        final Rect rect = tester.getRect(button);

        // Menentukan titik tengah dan empat sisi tombol.
        final Map<String, Offset> touchPoints = {
          'Tengah': rect.center,
          'Atas': Offset(rect.center.dx, rect.top + _edgeInset),
          'Bawah': Offset(rect.center.dx, rect.bottom - _edgeInset),
          'Kiri': Offset(rect.left + _edgeInset, rect.center.dy),
          'Kanan': Offset(rect.right - _edgeInset, rect.center.dy),
        };

        for (final entry in touchPoints.entries) {
          final int previousCount = tapCount;

          await tester.tapAt(entry.value);
          await tester.pumpAndSettle();

          expect(
            tapCount,
            previousCount + 1,
            reason:
                'Sentuhan pada sisi ${entry.key} '
                'tidak menjalankan aksi dengan benar.',
          );

          debugPrint('$themeName - ${entry.key}: PASS');
        }

        expect(tapCount, touchPoints.length);
      });
    }
  });
}
