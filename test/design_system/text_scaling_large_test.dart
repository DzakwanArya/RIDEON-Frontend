import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rideon/core/theme/app_theme.dart';
import 'package:rideon/core/theme/theme_provider.dart';
import 'package:rideon/dev/design_system/pages/design_system_page.dart';
import 'package:rideon/shared/widgets/app_button.dart';
import 'package:rideon/shared/widgets/app_text_field.dart';
import 'package:rideon/shared/widgets/bento_card.dart';

// Konfigurasi pengujian text scaling.
const double _textScale = 1.5;
const double _minimumTouchTarget = 48.0;
const double _baselineButtonHeight = 52.0;
const double _mediumButtonHeight = 57.0;
const double _mediumInputHeight = 92.0;
const double _baselineBentoHeight = 171.0;
const double _mediumBentoHeight = 189.0;

const Size _screenSize = Size(430, 932);

const String _driverName = 'Driver RIDEON';
const String _updatedDriverName = 'Driver Baru';

// Mengatur ukuran layar pengujian.
Future<void> _configureScreen(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(_screenSize);

  addTearDown(() async {
    await tester.binding.setSurfaceSize(null);
  });
}

// Menyiapkan widget dengan text scaling 150%.
Future<void> _pumpLargeTextWidget(
  WidgetTester tester, {
  required ThemeMode themeMode,
  required Widget child,
}) async {
  await _configureScreen(tester);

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

// Menyiapkan halaman Design System.
Future<void> _pumpLargeDesignSystem(
  WidgetTester tester, {
  required ThemeMode themeMode,
}) async {
  await _configureScreen(tester);

  SharedPreferences.setMockInitialValues({'theme_mode': themeMode.name});

  final themeProvider = ThemeProvider();
  await themeProvider.loadTheme();

  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => themeProvider,
      child: Consumer<ThemeProvider>(
        builder: (context, provider, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: provider.themeMode,
            builder: (context, child) {
              return MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(_textScale)),
                child: child!,
              );
            },
            home: const DesignSystemPage(),
          );
        },
      ),
    ),
  );

  await tester.pump();
}

// Memastikan teks menggunakan skala yang sesuai.
void _expectTextScale(WidgetTester tester, Finder finder) {
  expect(finder, findsOneWidget);

  final context = tester.element(finder);
  final scaler = MediaQuery.textScalerOf(context);

  expect(
    scaler.scale(16),
    closeTo(24, 0.001),
    reason: 'Font 16 harus menjadi 24 pada skala 150%.',
  );

  expect(
    scaler.scale(24),
    closeTo(36, 0.001),
    reason: 'Font 24 harus menjadi 36 pada skala 150%.',
  );
}

// Memastikan paragraf tidak terpotong oleh batas baris.
void _expectTextRendering(WidgetTester tester, Finder finder) {
  expect(finder, findsOneWidget);

  final paragraph = tester.renderObject<RenderParagraph>(finder);

  expect(
    paragraph.hasSize,
    isTrue,
    reason: 'Teks harus memiliki ukuran rendering.',
  );

  expect(paragraph.size.width, greaterThan(0));

  expect(paragraph.size.height, greaterThan(0));

  expect(
    paragraph.didExceedMaxLines,
    isFalse,
    reason: 'Teks tidak boleh terpotong oleh maxLines.',
  );

  expect(tester.takeException(), isNull);
}

// Mengukur perubahan tinggi komponen.
void _printHeightChange({
  required String themeName,
  required String component,
  required double previousHeight,
  required double currentHeight,
  required String reference,
}) {
  final difference = currentHeight - previousHeight;

  final percentage = difference / previousHeight * 100;

  debugPrint(
    '$themeName - $component Height Change '
    '($reference): '
    '${difference.toStringAsFixed(1)} dp '
    '(${percentage.toStringAsFixed(1)}%)',
  );
}

// Memastikan komponen memiliki area sentuh minimum.
void _expectMinimumTouchTarget(Size size) {
  expect(size.width, greaterThanOrEqualTo(_minimumTouchTarget));

  expect(size.height, greaterThanOrEqualTo(_minimumTouchTarget));
}

// Membersihkan widget setelah pengujian.
Future<void> _disposeWidget(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}

void main() {
  group('TXT-03 Text Scaling 150% Verification', () {
    for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
      final themeName = themeMode == ThemeMode.light
          ? 'Light Mode'
          : 'Dark Mode';

      testWidgets('SCL-13 TextScaler 1.5x - $themeName', (tester) async {
        await _pumpLargeTextWidget(
          tester,
          themeMode: themeMode,
          child: const Text('RIDEON'),
        );

        final textFinder = find.text('RIDEON');

        // Memeriksa skala teks dan tema aktif.
        _expectTextScale(tester, textFinder);

        final brightness = Theme.of(tester.element(textFinder)).brightness;

        expect(
          brightness,
          themeMode == ThemeMode.light ? Brightness.light : Brightness.dark,
        );

        expect(tester.takeException(), isNull);

        debugPrint('$themeName - TextScaler 1.5x: PASS');

        await _disposeWidget(tester);
      });

      testWidgets('SCL-14 Typography rendering - $themeName', (tester) async {
        await _pumpLargeTextWidget(
          tester,
          themeMode: themeMode,
          child: Builder(
            builder: (context) {
              final typography = Theme.of(context).textTheme;

              // Menampilkan berbagai tingkatan typography.
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('RIDEON', style: typography.displayLarge),
                  const SizedBox(height: 16),
                  Text('Pendapatan Harian', style: typography.headlineMedium),
                  const SizedBox(height: 16),
                  Text('Ringkasan Keuangan', style: typography.titleLarge),
                  const SizedBox(height: 16),
                  Text(
                    'Catat pendapatan dan pengeluaran.',
                    style: typography.bodyLarge,
                  ),
                  const SizedBox(height: 16),
                  Text('Informasi tambahan', style: typography.bodySmall),
                  const SizedBox(height: 16),
                  Text('Simpan', style: typography.labelLarge),
                ],
              );
            },
          ),
        );

        const labels = [
          'RIDEON',
          'Pendapatan Harian',
          'Ringkasan Keuangan',
          'Catat pendapatan dan pengeluaran.',
          'Informasi tambahan',
          'Simpan',
        ];

        // Memeriksa setiap teks pada skala 150%.
        for (final label in labels) {
          final finder = find.text(label);

          _expectTextScale(tester, finder);
          _expectTextRendering(tester, finder);

          debugPrint('$themeName - Typography $label: PASS');
        }

        await _disposeWidget(tester);
      });

      testWidgets('SCL-15 Button rendering and interaction - $themeName', (
        tester,
      ) async {
        var callbackCount = 0;

        await _pumpLargeTextWidget(
          tester,
          themeMode: themeMode,
          child: AppButton(
            label: 'Simpan',
            fullWidth: true,
            onPressed: () {
              callbackCount++;
            },
          ),
        );

        final buttonFinder = find.descendant(
          of: find.byType(AppButton),
          matching: find.byWidgetPredicate(
            (widget) => widget is ButtonStyleButton,
          ),
        );

        final labelFinder = find.descendant(
          of: find.byType(AppButton),
          matching: find.text('Simpan'),
        );

        expect(buttonFinder, findsOneWidget);

        _expectTextScale(tester, labelFinder);
        _expectTextRendering(tester, labelFinder);

        // Mengukur ukuran tombol.
        final size = tester.getSize(buttonFinder);

        _expectMinimumTouchTarget(size);

        debugPrint(
          '$themeName - Button: '
          '${size.width} x ${size.height} dp',
        );

        _printHeightChange(
          themeName: themeName,
          component: 'Button',
          previousHeight: _baselineButtonHeight,
          currentHeight: size.height,
          reference: '100%',
        );

        _printHeightChange(
          themeName: themeName,
          component: 'Button',
          previousHeight: _mediumButtonHeight,
          currentHeight: size.height,
          reference: '130%',
        );

        // Memastikan callback tetap berfungsi.
        await tester.tap(buttonFinder);
        await tester.pumpAndSettle();

        expect(callbackCount, 1);
        expect(tester.takeException(), isNull);

        debugPrint('$themeName - Button Interaction: PASS');

        await _disposeWidget(tester);
      });

      testWidgets('SCL-16 Input rendering and interaction - $themeName', (
        tester,
      ) async {
        final controller = TextEditingController(text: _driverName);

        addTearDown(() async {
          await _disposeWidget(tester);
          controller.dispose();
        });

        var changedCount = 0;

        await _pumpLargeTextWidget(
          tester,
          themeMode: themeMode,
          child: AppTextField(
            label: 'Nama Driver',
            hint: 'Masukkan nama driver',
            controller: controller,
            prefixIcon: Icons.person_outline,
            onChanged: (_) {
              changedCount++;
            },
          ),
        );

        final inputFinder = find.byType(AppTextField);

        final editableFinder = find.descendant(
          of: inputFinder,
          matching: find.byType(EditableText),
        );

        expect(inputFinder, findsOneWidget);
        expect(editableFinder, findsOneWidget);

        _expectTextScale(tester, editableFinder);

        final size = tester.getSize(inputFinder);

        _expectMinimumTouchTarget(size);

        debugPrint(
          '$themeName - Input: '
          '${size.width} x ${size.height} dp',
        );

        _printHeightChange(
          themeName: themeName,
          component: 'Input',
          previousHeight: _mediumInputHeight,
          currentHeight: size.height,
          reference: '130%',
        );

        // Memastikan nilai awal tetap tersedia.
        expect(controller.text, _driverName);

        // Menguji fokus dan perubahan nilai input.
        await tester.tap(editableFinder);
        await tester.pump();

        final editable = tester.widget<EditableText>(editableFinder);

        expect(editable.focusNode.hasFocus, isTrue);

        await tester.enterText(editableFinder, _updatedDriverName);

        await tester.pump();

        expect(controller.text, _updatedDriverName);
        expect(changedCount, greaterThan(0));
        expect(tester.takeException(), isNull);

        debugPrint('$themeName - Input Interaction: PASS');
      });

      testWidgets('SCL-17 BentoCard rendering - $themeName', (tester) async {
        await _pumpLargeTextWidget(
          tester,
          themeMode: themeMode,
          child: const BentoCard(
            title: 'Pendapatan Bersih',
            value: 'Rp130.000',
            subtitle: 'Pendapatan hari ini',
            icon: Icons.account_balance_wallet_outlined,
            variant: BentoCardVariant.balance,
          ),
        );

        final cardFinder = find.byType(BentoCard);

        expect(cardFinder, findsOneWidget);

        const labels = [
          'Pendapatan Bersih',
          'Rp130.000',
          'Pendapatan hari ini',
        ];

        // Memastikan informasi keuangan tetap terlihat.
        for (final label in labels) {
          final finder = find.descendant(
            of: cardFinder,
            matching: find.text(label),
          );

          _expectTextScale(tester, finder);
          _expectTextRendering(tester, finder);

          debugPrint('$themeName - BentoCard $label: PASS');
        }

        final size = tester.getSize(cardFinder);

        expect(size.width, greaterThan(0));
        expect(size.height, greaterThan(0));

        debugPrint(
          '$themeName - BentoCard: '
          '${size.width} x ${size.height} dp',
        );

        _printHeightChange(
          themeName: themeName,
          component: 'BentoCard',
          previousHeight: _baselineBentoHeight,
          currentHeight: size.height,
          reference: '100%',
        );

        _printHeightChange(
          themeName: themeName,
          component: 'BentoCard',
          previousHeight: _mediumBentoHeight,
          currentHeight: size.height,
          reference: '130%',
        );

        expect(tester.takeException(), isNull);

        await _disposeWidget(tester);
      });

      testWidgets('SCL-18 Design System scrolling - $themeName', (
        tester,
      ) async {
        await _pumpLargeDesignSystem(tester, themeMode: themeMode);

        final pageFinder = find.byType(DesignSystemPage);

        expect(pageFinder, findsOneWidget);

        _expectTextScale(tester, pageFinder);

        final listFinder = find
            .descendant(of: pageFinder, matching: find.byType(ListView))
            .first;

        expect(listFinder, findsOneWidget);

        final scrollableFinder = find
            .descendant(of: listFinder, matching: find.byType(Scrollable))
            .first;

        final scrollableState = tester.state<ScrollableState>(scrollableFinder);

        final position = scrollableState.position;

        var scrollSteps = 0;

        const maximumScrollSteps = 200;

        expect(tester.takeException(), isNull);

        // Menguji seluruh halaman secara bertahap.
        while (position.extentAfter > 1 && scrollSteps < maximumScrollSteps) {
          final previousOffset = position.pixels;

          final nextOffset = (previousOffset + 250)
              .clamp(position.minScrollExtent, position.maxScrollExtent)
              .toDouble();

          position.jumpTo(nextOffset);

          await tester.pump(const Duration(milliseconds: 100));

          scrollSteps++;

          expect(
            tester.takeException(),
            isNull,
            reason:
                'Terjadi layout error pada scroll '
                'step $scrollSteps.',
          );

          expect(
            position.pixels,
            greaterThan(previousOffset),
            reason: 'Halaman harus tetap dapat digulir.',
          );
        }

        // Memastikan bagian akhir halaman dapat dicapai.
        expect(
          position.extentAfter,
          lessThanOrEqualTo(1),
          reason:
              'Bagian akhir Design System harus '
              'dapat dicapai.',
        );

        expect(scrollSteps, greaterThan(0));

        // Memastikan halaman dapat kembali ke awal.
        position.jumpTo(position.minScrollExtent);
        await tester.pump();

        expect(position.pixels, closeTo(position.minScrollExtent, 0.001));

        expect(tester.takeException(), isNull);

        debugPrint('$themeName - Design System Scrolling: PASS');

        debugPrint('$themeName - Scroll Steps: $scrollSteps');

        await _disposeWidget(tester);
      });
    }
  });
}
