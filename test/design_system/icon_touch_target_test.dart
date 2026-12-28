import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rideon/core/theme/app_theme.dart';
import 'package:rideon/core/theme/theme_provider.dart';
import 'package:rideon/dev/design_system/pages/design_system_page.dart';

// Standar minimum area sentuh Android.
const double _minimumTouchTarget = 48.0;

// Jarak titik sentuhan dari batas widget.
const double _edgeInset = 4.0;

// Menyiapkan halaman dengan navigasi dan tema RIDEON.
Future<void> _pumpIconTouchTargetPage(
  WidgetTester tester, {
  required ThemeMode themeMode,
}) async {
  await tester.binding.setSurfaceSize(const Size(430, 932));

  addTearDown(() async {
    await tester.binding.setSurfaceSize(null);
  });

  // Menyiapkan penyimpanan tema untuk pengujian.
  SharedPreferences.setMockInitialValues({'theme_mode': themeMode.name});

  final ThemeProvider themeProvider = ThemeProvider();

  await themeProvider.loadTheme();

  // Menyiapkan halaman awal dan Design System Preview.
  await tester.pumpWidget(
    ChangeNotifierProvider<ThemeProvider>(
      create: (_) => themeProvider,
      child: Consumer<ThemeProvider>(
        builder: (context, provider, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: provider.themeMode,
            home: Scaffold(
              body: Center(
                child: Builder(
                  builder: (context) {
                    return ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const DesignSystemPage(),
                          ),
                        );
                      },
                      child: const Text('Buka Design System'),
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    ),
  );

  await tester.pump();

  // Membuka halaman melalui Navigator agar BackButton tersedia.
  await tester.tap(find.text('Buka Design System'));

  await _finishAnimation(tester);

  expect(find.byType(DesignSystemPage), findsOneWidget);
}

// Menyelesaikan animasi tanpa menunggu loading tanpa batas.
Future<void> _finishAnimation(WidgetTester tester) async {
  await tester.pump();

  for (int frame = 0; frame < 10; frame++) {
    await tester.pump(const Duration(milliseconds: 100));
  }

  await tester.pump();
  await tester.pump();
}

// Mencari tombol navigasi kembali pada AppBar.
Finder _findBackButton() {
  return find.descendant(
    of: find.byType(AppBar),
    matching: find.byType(BackButton),
  );
}

// Mencari tombol ikon menu tema yang sebenarnya.
Finder _findThemeMenuButton() {
  return find.descendant(
    of: find.byType(PopupMenuButton<ThemeMode>),
    matching: find.byType(IconButton),
  );
}

// Memastikan ukuran widget memenuhi minimum 48 dp.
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

// Menentukan lima titik sentuhan pada widget.
Map<String, Offset> _getTouchPoints(Rect rect) {
  return {
    'Tengah': rect.center,
    'Atas': Offset(rect.center.dx, rect.top + _edgeInset),
    'Bawah': Offset(rect.center.dx, rect.bottom - _edgeInset),
    'Kiri': Offset(rect.left + _edgeInset, rect.center.dy),
    'Kanan': Offset(rect.right - _edgeInset, rect.center.dy),
  };
}

// Memastikan seluruh pilihan menu tema ditampilkan.
void _expectThemeMenuVisible() {
  expect(find.text('Light Mode'), findsOneWidget);

  expect(find.text('Dark Mode'), findsOneWidget);

  expect(find.text('System Mode'), findsOneWidget);
}

void main() {
  group('TTV-02 Icon Button Touch Target', () {
    for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
      final String themeName = themeMode == ThemeMode.light
          ? 'Light Mode'
          : 'Dark Mode';

      // Mengukur ukuran tombol navigasi kembali.
      testWidgets('Back button memenuhi 48 dp - $themeName', (tester) async {
        await _pumpIconTouchTargetPage(tester, themeMode: themeMode);

        _expectMinimumTouchTarget(
          tester,
          _findBackButton(),
          componentName: 'Back Button - $themeName',
        );
      });

      // Mengukur ukuran tombol menu tema.
      testWidgets('Theme menu memenuhi 48 dp - $themeName', (tester) async {
        await _pumpIconTouchTargetPage(tester, themeMode: themeMode);

        _expectMinimumTouchTarget(
          tester,
          _findThemeMenuButton(),
          componentName: 'Theme Menu Button - $themeName',
        );
      });

      // Menguji lima titik sentuhan pada menu tema.
      testWidgets('Theme menu menerima lima titik sentuhan '
          '- $themeName', (tester) async {
        await _pumpIconTouchTargetPage(tester, themeMode: themeMode);

        final Finder button = _findThemeMenuButton();

        expect(button, findsOneWidget);

        final Rect rect = tester.getRect(button);

        final Map<String, Offset> touchPoints = _getTouchPoints(rect);

        for (final entry in touchPoints.entries) {
          // Membuka menu melalui koordinat sentuhan.
          await tester.tapAt(entry.value);

          await _finishAnimation(tester);

          _expectThemeMenuVisible();

          // Menutup popup tanpa mengubah tema.
          final BuildContext pageContext = tester.element(
            find.byType(DesignSystemPage),
          );

          Navigator.of(pageContext).pop();

          await _finishAnimation(tester);

          expect(find.text('Light Mode'), findsNothing);

          expect(find.text('Dark Mode'), findsNothing);

          expect(find.text('System Mode'), findsNothing);

          expect(find.byType(DesignSystemPage), findsOneWidget);

          debugPrint(
            '$themeName - Theme Menu '
            '${entry.key}: PASS',
          );
        }
      });

      // Menguji lima titik sentuhan tombol kembali.
      testWidgets('Back button menerima lima titik sentuhan '
          '- $themeName', (tester) async {
        await _pumpIconTouchTargetPage(tester, themeMode: themeMode);

        final Finder button = _findBackButton();

        expect(button, findsOneWidget);

        final Rect rect = tester.getRect(button);

        final Map<String, Offset> touchPoints = _getTouchPoints(rect);

        int completedPoints = 0;

        for (final entry in touchPoints.entries) {
          // Menjalankan navigasi melalui sentuhan.
          await tester.tapAt(entry.value);

          await _finishAnimation(tester);

          expect(
            find.byType(DesignSystemPage),
            findsNothing,
            reason:
                'Back button sisi ${entry.key} '
                'tidak menjalankan navigasi.',
          );

          expect(find.text('Buka Design System'), findsOneWidget);

          completedPoints++;

          debugPrint(
            '$themeName - Back Button '
            '${entry.key}: PASS',
          );

          // Membuka kembali halaman untuk titik berikutnya.
          if (completedPoints < touchPoints.length) {
            await tester.tap(find.text('Buka Design System'));

            await _finishAnimation(tester);

            expect(find.byType(DesignSystemPage), findsOneWidget);
          }
        }

        expect(completedPoints, touchPoints.length);
      });
    }
  });
}
