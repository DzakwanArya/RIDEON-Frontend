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

// Konfigurasi text scaling dan ukuran layar pengujian
const double _textScale = 1.3;
const double _minimumTouchTarget = 48.0;
const Size _screenSize = Size(430, 932);

// Dimensi komponen berdasarkan hasil TXT-01
const double _baselineButtonHeight = 52.0;
const double _baselineBentoHeight = 171.0;

// Data dummy untuk pengujian komponen
const String _driverName = 'Driver RIDEON';
const String _updatedDriverName = 'Driver Baru RIDEON';

// Mengatur ukuran layar pengujian
Future<void> _configureScreen(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(_screenSize);

  addTearDown(() async {
    await tester.binding.setSurfaceSize(null);
  });
}

// Menjalankan widget dengan text scaling 130%
Future<void> _pumpScaledWidget(
  WidgetTester tester,
  Widget child, {
  required ThemeMode themeMode,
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

// Menjalankan Design System dengan text scaling 130%
Future<void> _pumpScaledDesignSystem(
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

// Memastikan ukuran teks mengikuti skala 130%
void _expectMediumScale(WidgetTester tester, Finder finder) {
  expect(finder, findsOneWidget);

  final context = tester.element(finder);
  final textScaler = MediaQuery.textScalerOf(context);

  expect(textScaler.scale(12), closeTo(15.6, 0.001));
  expect(textScaler.scale(14), closeTo(18.2, 0.001));
  expect(textScaler.scale(16), closeTo(20.8, 0.001));
  expect(textScaler.scale(24), closeTo(31.2, 0.001));
  expect(textScaler.scale(32), closeTo(41.6, 0.001));
  expect(textScaler.scale(36), closeTo(46.8, 0.001));
}

// Memastikan tidak ada exception selama rendering
void _expectNoRenderingException(WidgetTester tester) {
  expect(
    tester.takeException(),
    isNull,
    reason: 'Tidak boleh ada rendering exception.',
  );
}

// Memeriksa paragraf dan skala teks aktual
void _expectReadableText(WidgetTester tester, Finder finder) {
  expect(finder, findsOneWidget);

  final paragraphFinder = find.descendant(
    of: finder,
    matching: find.byType(RichText),
  );

  expect(paragraphFinder, findsOneWidget);

  final paragraph = tester.renderObject<RenderParagraph>(paragraphFinder);

  expect(paragraph.textScaler.scale(14), closeTo(18.2, 0.001));

  expect(
    paragraph.didExceedMaxLines,
    isFalse,
    reason: 'Teks tidak boleh terpotong karena batas baris.',
  );

  expect(paragraph.size.width, greaterThan(0));
  expect(paragraph.size.height, greaterThan(0));
}

// Mencari tombol Material di dalam AppButton
Finder _findMaterialButton() {
  return find.descendant(
    of: find.byType(AppButton),
    matching: find.byWidgetPredicate((widget) => widget is ButtonStyleButton),
  );
}

// Mencari input yang dapat diedit
Finder _findEditableText() {
  return find.descendant(
    of: find.byType(AppTextField),
    matching: find.byType(EditableText),
  );
}

// Menampilkan perbandingan ukuran komponen
void _printMeasurement({
  required String mode,
  required String component,
  required Size size,
  required double baselineHeight,
}) {
  final difference = size.height - baselineHeight;

  final percentage = difference / baselineHeight * 100;

  debugPrint(
    '$mode - $component: '
    '${size.width.toStringAsFixed(1)} x '
    '${size.height.toStringAsFixed(1)} dp',
  );

  debugPrint(
    '$mode - $component Height Change: '
    '${difference.toStringAsFixed(1)} dp '
    '(${percentage.toStringAsFixed(1)}%)',
  );
}

void main() {
  group('TXT-02 Text Scaling 130% Verification', () {
    for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
      final mode = themeMode == ThemeMode.light ? 'Light Mode' : 'Dark Mode';

      // SCL-07: Memastikan TextScaler menggunakan skala 1.3
      testWidgets('SCL-07 TextScaler 1.3x - $mode', (tester) async {
        await _pumpScaledWidget(
          tester,
          const Text('RIDEON'),
          themeMode: themeMode,
        );

        _expectMediumScale(tester, find.text('RIDEON'));

        final context = tester.element(find.text('RIDEON'));

        expect(
          Theme.of(context).brightness,
          themeMode == ThemeMode.light ? Brightness.light : Brightness.dark,
        );

        _expectReadableText(tester, find.text('RIDEON'));

        _expectNoRenderingException(tester);

        debugPrint('$mode - TextScaler 1.3x: PASS');
      });

      // SCL-08: Memastikan typography dapat dirender
      testWidgets('SCL-08 Typography rendering - $mode', (tester) async {
        await _pumpScaledWidget(
          tester,
          Builder(
            builder: (context) {
              final typography = Theme.of(context).textTheme;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('RIDEON', style: typography.displayLarge),
                  const SizedBox(height: 12),
                  Text('Pendapatan Harian', style: typography.headlineLarge),
                  const SizedBox(height: 12),
                  Text('Ringkasan Keuangan', style: typography.titleLarge),
                  const SizedBox(height: 12),
                  Text(
                    'Catat pendapatan dan pengeluaran.',
                    style: typography.bodyLarge,
                  ),
                  const SizedBox(height: 12),
                  Text('Informasi tambahan', style: typography.bodySmall),
                  const SizedBox(height: 12),
                  Text('Simpan', style: typography.labelLarge),
                ],
              );
            },
          ),
          themeMode: themeMode,
        );

        const typographySamples = [
          'RIDEON',
          'Pendapatan Harian',
          'Ringkasan Keuangan',
          'Catat pendapatan dan pengeluaran.',
          'Informasi tambahan',
          'Simpan',
        ];

        for (final sample in typographySamples) {
          final finder = find.text(sample);

          _expectMediumScale(tester, finder);
          _expectReadableText(tester, finder);

          debugPrint('$mode - Typography $sample: PASS');
        }

        _expectNoRenderingException(tester);
      });

      // SCL-09: Memastikan button tetap dapat digunakan
      testWidgets('SCL-09 Button rendering and interaction - $mode', (
        tester,
      ) async {
        int callbackCount = 0;

        await _pumpScaledWidget(
          tester,
          AppButton(
            label: 'Simpan Pendapatan',
            fullWidth: true,
            onPressed: () {
              callbackCount++;
            },
          ),
          themeMode: themeMode,
        );

        final button = _findMaterialButton();
        final label = find.text('Simpan Pendapatan');

        expect(button, findsOneWidget);

        _expectMediumScale(tester, label);
        _expectReadableText(tester, label);

        final size = tester.getSize(button);

        expect(size.width, greaterThanOrEqualTo(_minimumTouchTarget));

        expect(size.height, greaterThanOrEqualTo(_minimumTouchTarget));

        _printMeasurement(
          mode: mode,
          component: 'Button',
          size: size,
          baselineHeight: _baselineButtonHeight,
        );

        await tester.tap(button);
        await tester.pumpAndSettle();

        expect(callbackCount, 1);

        _expectNoRenderingException(tester);

        debugPrint('$mode - Button Interaction: PASS');
      });

      // SCL-10: Memastikan input dapat menerima teks
      testWidgets('SCL-10 Input rendering and interaction - $mode', (
        tester,
      ) async {
        final controller = TextEditingController();

        final focusNode = FocusNode();

        int changedCount = 0;

        addTearDown(() async {
          await tester.pumpWidget(const SizedBox.shrink());

          controller.dispose();
          focusNode.dispose();
        });

        await _pumpScaledWidget(
          tester,
          AppTextField(
            label: 'Nama Driver',
            hint: 'Masukkan nama driver',
            controller: controller,
            focusNode: focusNode,
            prefixIcon: Icons.person_outline,
            onChanged: (_) {
              changedCount++;
            },
          ),
          themeMode: themeMode,
        );

        final editable = _findEditableText();

        expect(editable, findsOneWidget);

        _expectMediumScale(tester, editable);

        await tester.tap(editable);
        await tester.pump();

        expect(focusNode.hasFocus, isTrue);

        await tester.enterText(editable, _driverName);

        await tester.pump();

        expect(controller.text, _driverName);

        await tester.enterText(editable, _updatedDriverName);

        await tester.pump();

        expect(controller.text, _updatedDriverName);

        expect(changedCount, greaterThanOrEqualTo(2));

        final editableWidget = tester.widget<EditableText>(editable);

        expect(editableWidget.controller.text, _updatedDriverName);

        final fieldSize = tester.getSize(find.byType(AppTextField));

        debugPrint(
          '$mode - Input: '
          '${fieldSize.width.toStringAsFixed(1)} x '
          '${fieldSize.height.toStringAsFixed(1)} dp',
        );

        focusNode.unfocus();

        await tester.pump();

        _expectNoRenderingException(tester);

        debugPrint('$mode - Input Interaction: PASS');
      });

      // SCL-11: Memastikan informasi BentoCard tetap dirender
      testWidgets('SCL-11 BentoCard rendering - $mode', (tester) async {
        await _pumpScaledWidget(
          tester,
          const BentoCard(
            title: 'Pendapatan Bersih',
            value: 'Rp130.000',
            subtitle: 'Pendapatan hari ini',
            icon: Icons.account_balance_wallet_outlined,
            variant: BentoCardVariant.balance,
          ),
          themeMode: themeMode,
        );

        const cardTexts = [
          'Pendapatan Bersih',
          'Rp130.000',
          'Pendapatan hari ini',
        ];

        for (final sample in cardTexts) {
          final finder = find.text(sample);

          _expectMediumScale(tester, finder);
          _expectReadableText(tester, finder);

          debugPrint('$mode - BentoCard $sample: PASS');
        }

        final card = find.byType(BentoCard);

        expect(card, findsOneWidget);

        final size = tester.getSize(card);

        expect(size.width, greaterThan(0));
        expect(size.height, greaterThan(0));

        _printMeasurement(
          mode: mode,
          component: 'BentoCard',
          size: size,
          baselineHeight: _baselineBentoHeight,
        );

        _expectNoRenderingException(tester);
      });

      // SCL-12: Memeriksa scrolling seluruh Design System
      testWidgets('SCL-12 Design System scrolling - $mode', (tester) async {
        await _pumpScaledDesignSystem(tester, themeMode: themeMode);

        expect(find.byType(DesignSystemPage), findsOneWidget);

        _expectMediumScale(tester, find.byType(DesignSystemPage));

        final listView = find.byType(ListView).first;

        expect(listView, findsOneWidget);

        final scrollable = find
            .descendant(of: listView, matching: find.byType(Scrollable))
            .first;

        final scrollState = tester.state<ScrollableState>(scrollable);

        int scrollSteps = 0;

        _expectNoRenderingException(tester);

        // Menelusuri halaman sampai batas scroll terakhir
        while (scrollState.position.extentAfter > 0.5 && scrollSteps < 150) {
          final previousOffset = scrollState.position.pixels;

          await tester.drag(listView, const Offset(0, -350));

          await tester.pump(const Duration(milliseconds: 250));

          await tester.pump();

          scrollSteps++;

          _expectNoRenderingException(tester);

          if (scrollState.position.pixels <= previousOffset &&
              scrollState.position.extentAfter > 0.5) {
            fail('Scrolling berhenti sebelum akhir halaman.');
          }
        }

        expect(scrollSteps, greaterThan(0));

        expect(
          scrollState.position.extentAfter,
          lessThanOrEqualTo(0.5),
          reason: 'Harus mencapai akhir Design System.',
        );

        expect(find.byType(DesignSystemPage), findsOneWidget);

        _expectNoRenderingException(tester);

        debugPrint('$mode - Design System Scrolling: PASS');

        debugPrint('$mode - Scroll Steps: $scrollSteps');
      });
    }
  });
}
