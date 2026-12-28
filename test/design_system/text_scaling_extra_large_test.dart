import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rideon/core/theme/app_theme.dart';
import 'package:rideon/core/theme/app_typography.dart';
import 'package:rideon/core/theme/theme_provider.dart';
import 'package:rideon/dev/design_system/pages/design_system_page.dart';
import 'package:rideon/shared/widgets/app_button.dart';
import 'package:rideon/shared/widgets/app_text_field.dart';
import 'package:rideon/shared/widgets/bento_card.dart';

// Konfigurasi text scaling dan ukuran layar pengujian.
const double _textScale = 2.0;
const double _screenWidth = 430.0;
const double _screenHeight = 932.0;
const double _minimumTouchTarget = 48.0;

// Referensi hasil pengukuran tahap sebelumnya.
const double _baselineButtonHeight = 52.0;
const double _mediumButtonHeight = 57.0;
const double _largeButtonHeight = 61.0;

const double _mediumInputHeight = 92.0;
const double _largeInputHeight = 101.0;

const double _baselineCardHeight = 171.0;
const double _mediumCardHeight = 189.0;
const double _largeCardHeight = 203.0;

const String _initialName = 'Driver RIDEON';
const String _updatedName = 'Driver Baru';

// Mengatur ukuran layar widget testing.
Future<void> _configureScreen(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(_screenWidth, _screenHeight));

  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.binding.setSurfaceSize(null);
  });
}

// Menerapkan text scaling 200% pada seluruh widget.
Widget _scaledBuilder(BuildContext context, Widget? child) {
  return MediaQuery(
    data: MediaQuery.of(context)
        .copyWith(textScaler: const TextScaler.linear(_textScale)),
    child: child ?? const SizedBox.shrink(),
  );
}

// Menampilkan komponen dalam lingkungan pengujian.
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
      builder: _scaledBuilder,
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

// Menampilkan halaman Design System dengan tema aktif.
Future<void> _pumpScaledDesignSystem(
  WidgetTester tester, {
  required ThemeMode themeMode,
}) async {
  await _configureScreen(tester);

  SharedPreferences.setMockInitialValues({'theme_mode': themeMode.name});

  final themeProvider = ThemeProvider();

  await themeProvider.loadTheme();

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
            builder: _scaledBuilder,
            home: const DesignSystemPage(),
          );
        },
      ),
    ),
  );

  await tester.pump();
}

// Memastikan text scaler diterapkan dengan benar.
void _expectTextScale(WidgetTester tester, Finder finder) {
  expect(finder, findsOneWidget);

  final context = tester.element(finder);
  final scaler = MediaQuery.textScalerOf(context);

  expect(scaler.scale(10), closeTo(20, 0.001));

  expect(scaler.scale(14), closeTo(28, 0.001));

  expect(scaler.scale(24), closeTo(48, 0.001));
}

// Memeriksa apakah teks melewati batas baris.
void _expectTextRendering(
  WidgetTester tester,
  Finder finder, {
  required String label,
  required String themeName,
}) {
  expect(finder, findsOneWidget, reason: 'Teks "$label" harus tersedia.');

  final paragraph = tester.renderObject<RenderParagraph>(finder);

  expect(
    paragraph.hasSize,
    isTrue,
    reason: 'Teks "$label" harus memiliki ukuran.',
  );

  expect(paragraph.size.width, greaterThan(0));

  expect(paragraph.size.height, greaterThan(0));

  expect(
    paragraph.didExceedMaxLines,
    isFalse,
    reason: 'Teks "$label" melebihi batas baris.',
  );

  debugPrint('$themeName - $label: PASS');
}

// Menghitung perubahan tinggi komponen.
void _printHeightChange({
  required String themeName,
  required String component,
  required String reference,
  required double previousHeight,
  required double currentHeight,
}) {
  final difference = currentHeight - previousHeight;

  final percentage = (difference / previousHeight) * 100;

  debugPrint(
    '$themeName - $component Height Change ($reference): '
    '${difference.toStringAsFixed(1)} dp '
    '(${percentage.toStringAsFixed(1)}%)',
  );
}

// Memeriksa ukuran komponen.
Size _expectComponentSize(
  WidgetTester tester,
  Finder finder, {
  required String themeName,
  required String component,
}) {
  expect(finder, findsOneWidget);

  final size = tester.getSize(finder);

  expect(size.width, greaterThan(0));
  expect(size.height, greaterThan(0));

  expect(
    size.width,
    lessThanOrEqualTo(_screenWidth),
    reason: '$component melebihi lebar layar.',
  );

  debugPrint(
    '$themeName - $component: '
    '${size.width.toStringAsFixed(1)} x '
    '${size.height.toStringAsFixed(1)} dp',
  );

  return size;
}

// Memastikan tidak ada rendering exception.
void _expectNoException() {
  expect(
    TestWidgetsFlutterBinding.instance.takeException(),
    isNull,
    reason: 'Tidak boleh ada rendering exception.',
  );
}

// Membersihkan widget sebelum pengujian selesai.
Future<void> _disposeWidget(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}

void main() {
  group('TXT-04 Text Scaling 200% Verification', () {
    for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
      final themeName = themeMode == ThemeMode.light
          ? 'Light Mode'
          : 'Dark Mode';

      // SCL-19: Memastikan text scaling 200% aktif.
      testWidgets('SCL-19 TextScaler 2.0x - $themeName', (tester) async {
        await _pumpScaledWidget(
          tester,
          const Text('RIDEON'),
          themeMode: themeMode,
        );

        _expectTextScale(tester, find.text('RIDEON'));

        _expectNoException();

        debugPrint('$themeName - TextScaler 2.0x: PASS');

        await _disposeWidget(tester);
      });

      // SCL-20: Memeriksa rendering berbagai typography.
      testWidgets('SCL-20 Typography rendering - $themeName', (tester) async {
        await _pumpScaledWidget(
          tester,
          Builder(
            builder: (context) {
              final textTheme = Theme.of(context).textTheme;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'RIDEON',
                    style: AppTypography.brand(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Pendapatan Harian', style: textTheme.headlineMedium),
                  const SizedBox(height: 16),
                  Text('Ringkasan Keuangan', style: textTheme.titleLarge),
                  const SizedBox(height: 16),
                  Text(
                    'Catat pendapatan dan pengeluaran.',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  Text('Informasi tambahan', style: textTheme.bodySmall),
                  const SizedBox(height: 16),
                  Text('Simpan', style: textTheme.labelLarge),
                ],
              );
            },
          ),
          themeMode: themeMode,
        );

        const labels = [
          'RIDEON',
          'Pendapatan Harian',
          'Ringkasan Keuangan',
          'Catat pendapatan dan pengeluaran.',
          'Informasi tambahan',
          'Simpan',
        ];

        for (final label in labels) {
          final finder = find.text(label);

          _expectTextRendering(
            tester,
            finder,
            label: 'Typography $label',
            themeName: themeName,
          );

          _expectTextScale(tester, finder);
        }

        _expectNoException();

        await _disposeWidget(tester);
      });

      // SCL-21: Memeriksa ukuran dan callback button.
      testWidgets('SCL-21 Button rendering and interaction - $themeName', (
        tester,
      ) async {
        int callbackCount = 0;

        await _pumpScaledWidget(
          tester,
          AppButton(
            label: 'Simpan',
            fullWidth: true,
            onPressed: () {
              callbackCount++;
            },
          ),
          themeMode: themeMode,
        );

        final button = find.descendant(
          of: find.byType(AppButton),
          matching: find.byWidgetPredicate(
            (widget) => widget is ButtonStyleButton,
          ),
        );

        final size = _expectComponentSize(
          tester,
          button,
          themeName: themeName,
          component: 'Button',
        );

        expect(size.width, greaterThanOrEqualTo(_minimumTouchTarget));

        expect(size.height, greaterThanOrEqualTo(_minimumTouchTarget));

        _expectTextRendering(
          tester,
          find.text('Simpan'),
          label: 'Button Label',
          themeName: themeName,
        );

        _expectTextScale(tester, find.text('Simpan'));

        _printHeightChange(
          themeName: themeName,
          component: 'Button',
          reference: '100%',
          previousHeight: _baselineButtonHeight,
          currentHeight: size.height,
        );

        _printHeightChange(
          themeName: themeName,
          component: 'Button',
          reference: '130%',
          previousHeight: _mediumButtonHeight,
          currentHeight: size.height,
        );

        _printHeightChange(
          themeName: themeName,
          component: 'Button',
          reference: '150%',
          previousHeight: _largeButtonHeight,
          currentHeight: size.height,
        );

        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pump();

        expect(callbackCount, 1);

        _expectNoException();

        debugPrint('$themeName - Button Interaction: PASS');

        await _disposeWidget(tester);
      });

      // SCL-22: Memeriksa focus dan perubahan nilai input.
      testWidgets('SCL-22 Input rendering and interaction - $themeName', (
        tester,
      ) async {
        final controller = TextEditingController(text: _initialName);

        final focusNode = FocusNode();

        addTearDown(() async {
          await _disposeWidget(tester);
          controller.dispose();
          focusNode.dispose();
        });

        String changedValue = '';

        await _pumpScaledWidget(
          tester,
          AppTextField(
            label: 'Nama Driver',
            hint: 'Masukkan nama driver',
            controller: controller,
            focusNode: focusNode,
            prefixIcon: Icons.person_outline,
            onChanged: (value) {
              changedValue = value;
            },
          ),
          themeMode: themeMode,
        );

        final input = find.byType(AppTextField);

        final editable = find.descendant(
          of: input,
          matching: find.byType(EditableText),
        );

        final size = _expectComponentSize(
          tester,
          input,
          themeName: themeName,
          component: 'Input',
        );

        expect(size.height, greaterThanOrEqualTo(_minimumTouchTarget));

        _expectTextScale(tester, editable);

        _printHeightChange(
          themeName: themeName,
          component: 'Input',
          reference: '130%',
          previousHeight: _mediumInputHeight,
          currentHeight: size.height,
        );

        _printHeightChange(
          themeName: themeName,
          component: 'Input',
          reference: '150%',
          previousHeight: _largeInputHeight,
          currentHeight: size.height,
        );

        expect(controller.text, _initialName);

        await tester.ensureVisible(editable);
        await tester.tap(editable);
        await tester.pump();

        expect(focusNode.hasFocus, isTrue);

        await tester.enterText(editable, _updatedName);

        await tester.pump();

        expect(controller.text, _updatedName);
        expect(changedValue, _updatedName);

        _expectNoException();

        debugPrint('$themeName - Input Interaction: PASS');

        await _disposeWidget(tester);
      });

      // SCL-23: Memeriksa teks dan ukuran BentoCard.
      testWidgets('SCL-23 BentoCard rendering - $themeName', (tester) async {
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

        const labels = [
          'Pendapatan Bersih',
          'Rp130.000',
          'Pendapatan hari ini',
        ];

        for (final label in labels) {
          final finder = find.text(label);

          _expectTextRendering(
            tester,
            finder,
            label: 'BentoCard $label',
            themeName: themeName,
          );

          _expectTextScale(tester, finder);
        }

        final size = _expectComponentSize(
          tester,
          find.byType(BentoCard),
          themeName: themeName,
          component: 'BentoCard',
        );

        _printHeightChange(
          themeName: themeName,
          component: 'BentoCard',
          reference: '100%',
          previousHeight: _baselineCardHeight,
          currentHeight: size.height,
        );

        _printHeightChange(
          themeName: themeName,
          component: 'BentoCard',
          reference: '130%',
          previousHeight: _mediumCardHeight,
          currentHeight: size.height,
        );

        _printHeightChange(
          themeName: themeName,
          component: 'BentoCard',
          reference: '150%',
          previousHeight: _largeCardHeight,
          currentHeight: size.height,
        );

        _expectNoException();

        await _disposeWidget(tester);
      });

      // SCL-24: Memeriksa scrolling seluruh Design System.
      testWidgets('SCL-24 Design System scrolling - $themeName', (
        tester,
      ) async {
        await _pumpScaledDesignSystem(tester, themeMode: themeMode);

        expect(find.byType(DesignSystemPage), findsOneWidget);

        _expectTextScale(tester, find.byType(DesignSystemPage));

        final scrollable = find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first;

        final scrollState = tester.state<ScrollableState>(scrollable);

        final position = scrollState.position;

        const maxScrollSteps = 300;
        const scrollDistance = 300.0;

        int forwardSteps = 0;
        int backwardSteps = 0;

        // Menggulir halaman sampai bagian paling bawah.
        while (position.extentAfter > 1 && forwardSteps < maxScrollSteps) {
          final previousOffset = position.pixels;

          await tester.drag(scrollable, const Offset(0, -scrollDistance));

          await tester.pump(const Duration(milliseconds: 100));

          _expectNoException();

          forwardSteps++;

          expect(
            position.pixels,
            greaterThan(previousOffset),
            reason: 'Scrolling ke bawah harus bergerak.',
          );
        }

        expect(forwardSteps, greaterThan(0));

        expect(
          position.extentAfter,
          lessThanOrEqualTo(1),
          reason: 'Halaman harus mencapai bagian akhir.',
        );

        // Menggulir halaman kembali ke bagian awal.
        while (position.extentBefore > 1 && backwardSteps < maxScrollSteps) {
          final previousOffset = position.pixels;

          await tester.drag(scrollable, const Offset(0, scrollDistance));

          await tester.pump(const Duration(milliseconds: 100));

          _expectNoException();

          backwardSteps++;

          expect(
            position.pixels,
            lessThan(previousOffset),
            reason: 'Scrolling ke atas harus bergerak.',
          );
        }

        expect(
          position.extentBefore,
          lessThanOrEqualTo(1),
          reason: 'Halaman harus kembali ke awal.',
        );

        _expectNoException();

        debugPrint('$themeName - Design System Scrolling: PASS');

        debugPrint(
          '$themeName - Forward Scroll Steps: '
          '$forwardSteps',
        );

        debugPrint(
          '$themeName - Backward Scroll Steps: '
          '$backwardSteps',
        );

        debugPrint(
          '$themeName - Total Scroll Steps: '
          '${forwardSteps + backwardSteps}',
        );

        await _disposeWidget(tester);
      });
    }
  });
}
