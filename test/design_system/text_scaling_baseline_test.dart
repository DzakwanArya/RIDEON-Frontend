import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rideon/core/theme/app_theme.dart';
import 'package:rideon/core/theme/theme_provider.dart';
import 'package:rideon/dev/design_system/pages/design_system_page.dart';
import 'package:rideon/shared/widgets/app_button.dart';
import 'package:rideon/shared/widgets/app_text_field.dart';
import 'package:rideon/shared/widgets/bento_card.dart';

const double _baselineScale = 1.0;
const Size _viewportSize = Size(430, 932);

// Menyiapkan ukuran layar pengujian
Future<void> _configureScreen(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(_viewportSize);

  addTearDown(() async {
    await tester.binding.setSurfaceSize(null);
  });
}

// Menyiapkan text scaling standar
Widget _applyTextScaling(BuildContext context, Widget? child) {
  return MediaQuery(
    data: MediaQuery.of(context)
        .copyWith(textScaler: TextScaler.linear(_baselineScale)),
    child: child!,
  );
}

// Menyiapkan reusable component
Future<void> _pumpScaledWidget(
  WidgetTester tester, {
  required Widget child,
  required ThemeMode themeMode,
}) async {
  await _configureScreen(tester);

  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      builder: _applyTextScaling,
      home: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: child,
          ),
        ),
      ),
    ),
  );

  await tester.pump();
}

// Menyiapkan halaman Design System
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
            builder: _applyTextScaling,
            home: const DesignSystemPage(),
          );
        },
      ),
    ),
  );

  await tester.pump();
}

// Memeriksa text scaler pada widget
void _expectBaselineScale(WidgetTester tester, Finder finder) {
  expect(finder, findsOneWidget);

  final context = tester.element(finder);
  final textScaler = MediaQuery.textScalerOf(context);

  expect(textScaler.scale(14), closeTo(14, 0.001));
  expect(textScaler.scale(16), closeTo(16, 0.001));
  expect(textScaler.scale(32), closeTo(32, 0.001));
}

// Memeriksa exception selama rendering
void _expectNoRenderingException(WidgetTester tester) {
  expect(
    tester.takeException(),
    isNull,
    reason: 'Tidak boleh terjadi rendering exception',
  );
}

// Menjalankan animasi secara terbatas
Future<void> _finishAnimation(WidgetTester tester) async {
  await tester.pump();

  for (var frame = 0; frame < 10; frame++) {
    await tester.pump(const Duration(milliseconds: 100));
  }

  await tester.pump();
  await tester.pump();
}

// Memeriksa posisi widget pada viewport
void _expectVisibleWidget(WidgetTester tester, Finder finder) {
  expect(finder, findsOneWidget);

  final rect = tester.getRect(finder);
  final viewport = Offset.zero & _viewportSize;

  expect(rect.width, greaterThan(0));
  expect(rect.height, greaterThan(0));
  expect(rect.overlaps(viewport), isTrue);
}

void main() {
  group('TXT-01 Text Scaling Baseline Verification', () {
    for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
      final themeName = themeMode == ThemeMode.light
          ? 'Light Mode'
          : 'Dark Mode';

      // Memastikan text scaling menggunakan 100 persen
      testWidgets('SCL-01 TextScaler 1.0x - $themeName', (tester) async {
        await _pumpScaledWidget(
          tester,
          themeMode: themeMode,
          child: const Text('RIDEON Baseline'),
        );

        final finder = find.text('RIDEON Baseline');

        _expectBaselineScale(tester, finder);

        final context = tester.element(finder);
        final brightness = Theme.of(context).brightness;

        expect(
          brightness,
          themeMode == ThemeMode.light ? Brightness.light : Brightness.dark,
        );

        _expectNoRenderingException(tester);

        debugPrint('$themeName - TextScaler 1.0x: PASS');
      });

      // Memeriksa rendering typography
      testWidgets('SCL-02 Typography rendering - $themeName', (tester) async {
        await _pumpScaledWidget(
          tester,
          themeMode: themeMode,
          child: Builder(
            builder: (context) {
              final textTheme = Theme.of(context).textTheme;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('RIDEON', style: textTheme.displayLarge),
                  Text('Pendapatan Harian', style: textTheme.headlineMedium),
                  Text('Ringkasan Keuangan', style: textTheme.titleLarge),
                  Text(
                    'Catat pendapatan dan pengeluaran.',
                    style: textTheme.bodyMedium,
                  ),
                  Text('Informasi tambahan', style: textTheme.bodySmall),
                  Text('Simpan', style: textTheme.labelLarge),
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

        for (final label in labels) {
          final finder = find.text(label);

          _expectVisibleWidget(tester, finder);
          _expectBaselineScale(tester, finder);

          debugPrint('$themeName - Typography $label: PASS');
        }

        _expectNoRenderingException(tester);
      });

      // Memeriksa rendering dan callback tombol
      testWidgets('SCL-03 Button rendering and interaction - $themeName', (
        tester,
      ) async {
        var callbackCount = 0;

        await _pumpScaledWidget(
          tester,
          themeMode: themeMode,
          child: AppButton(
            label: 'Simpan Pendapatan',
            icon: Icons.save_outlined,
            onPressed: () {
              callbackCount++;
            },
          ),
        );

        final button = find.byType(AppButton);
        final label = find.text('Simpan Pendapatan');

        _expectVisibleWidget(tester, button);
        _expectVisibleWidget(tester, label);
        _expectBaselineScale(tester, label);

        final buttonSize = tester.getSize(button);

        expect(buttonSize.height, greaterThanOrEqualTo(48));

        await tester.tap(label);
        await _finishAnimation(tester);

        expect(callbackCount, 1);

        _expectNoRenderingException(tester);

        debugPrint(
          '$themeName - Button: '
          '${buttonSize.width} x '
          '${buttonSize.height} dp',
        );

        debugPrint('$themeName - Button Interaction: PASS');
      });

      // Memeriksa input dan perubahan nilai
      testWidgets('SCL-04 Input rendering and interaction - $themeName', (
        tester,
      ) async {
        final controller = TextEditingController();
        var changedValue = '';

        addTearDown(() async {
          await tester.pumpWidget(const SizedBox.shrink());

          controller.dispose();
        });

        await _pumpScaledWidget(
          tester,
          themeMode: themeMode,
          child: AppTextField(
            controller: controller,
            label: 'Nominal Pendapatan',
            hint: 'Masukkan nominal',
            prefixIcon: Icons.payments_outlined,
            keyboardType: TextInputType.number,
            onChanged: (value) {
              changedValue = value;
            },
          ),
        );

        final field = find.byType(AppTextField);

        final editable = find.descendant(
          of: field,
          matching: find.byType(EditableText),
        );

        _expectVisibleWidget(tester, field);
        _expectBaselineScale(tester, editable);

        await tester.enterText(editable, '150000');
        await tester.pump();

        expect(controller.text, '150000');
        expect(changedValue, '150000');
        expect(find.text('150000'), findsOneWidget);

        FocusManager.instance.primaryFocus?.unfocus();

        await tester.pump();

        _expectNoRenderingException(tester);

        debugPrint('$themeName - Input Interaction: PASS');
      });

      // Memeriksa rendering kartu pendapatan
      testWidgets('SCL-05 BentoCard rendering - $themeName', (tester) async {
        await _pumpScaledWidget(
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

        final card = find.byType(BentoCard);

        const labels = [
          'Pendapatan Bersih',
          'Rp130.000',
          'Pendapatan hari ini',
        ];

        _expectVisibleWidget(tester, card);

        for (final label in labels) {
          final finder = find.text(label);

          _expectVisibleWidget(tester, finder);
          _expectBaselineScale(tester, finder);

          debugPrint('$themeName - BentoCard $label: PASS');
        }

        _expectNoRenderingException(tester);

        final cardSize = tester.getSize(card);

        debugPrint(
          '$themeName - BentoCard: '
          '${cardSize.width} x '
          '${cardSize.height} dp',
        );
      });

      // Memeriksa rendering halaman selama scrolling
      testWidgets('SCL-06 Design System scrolling - $themeName', (
        tester,
      ) async {
        await _pumpScaledDesignSystem(tester, themeMode: themeMode);

        final page = find.byType(DesignSystemPage);

        _expectBaselineScale(tester, page);
        _expectNoRenderingException(tester);

        final listView = find
            .descendant(of: page, matching: find.byType(ListView))
            .first;

        expect(listView, findsOneWidget);

        final scrollable = find
            .descendant(of: listView, matching: find.byType(Scrollable))
            .first;

        final scrollState = tester.state<ScrollableState>(scrollable);

        final position = scrollState.position;

        expect(position.maxScrollExtent, greaterThan(0));

        var scrollSteps = 0;
        const maxSteps = 200;

        // Memeriksa rendering sepanjang halaman
        while (position.extentAfter > 1 && scrollSteps < maxSteps) {
          final nextOffset = (position.pixels + 450)
              .clamp(position.minScrollExtent, position.maxScrollExtent)
              .toDouble();

          position.jumpTo(nextOffset);

          await _finishAnimation(tester);

          _expectNoRenderingException(tester);

          scrollSteps++;
        }

        expect(
          position.extentAfter,
          lessThanOrEqualTo(1),
          reason: 'Bagian akhir halaman harus dapat dicapai',
        );

        expect(scrollSteps, greaterThan(0));

        final footer = find.textContaining(
          'RIDEON Design System v1.0',
          findRichText: true,
        );

        expect(footer, findsWidgets);

        _expectNoRenderingException(tester);

        debugPrint('$themeName - Design System Scrolling: PASS');

        debugPrint('$themeName - Scroll Steps: $scrollSteps');

        // Menghapus halaman dan menghentikan animasi
        await tester.pumpWidget(const SizedBox.shrink());

        await tester.pump();
      });
    }
  });
}
