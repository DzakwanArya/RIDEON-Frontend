import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rideon/core/theme/app_theme.dart';
import 'package:rideon/core/theme/theme_provider.dart';
import 'package:rideon/dev/design_system/pages/design_system_page.dart';
import 'package:rideon/dev/design_system/widgets/card_detail_preview.dart';
import 'package:rideon/shared/widgets/app_button.dart';
import 'package:rideon/shared/widgets/app_card.dart';
import 'package:rideon/shared/widgets/bento_card.dart';

// Konfigurasi pengujian accessibility
const double _textScale = 2.0;
const double _minimumTouchTarget = 48.0;
const Size _screenSize = Size(430, 932);
const double _edgeInset = 4.0;

// Model skenario pengujian bottom sheet
class _ModalScenario {
  final String name;
  final String expectedValue;
  final String renderingId;
  final String interactionId;
  final bool isAppCard;

  const _ModalScenario({
    required this.name,
    required this.expectedValue,
    required this.renderingId,
    required this.interactionId,
    this.isAppCard = false,
  });
}

// Daftar modal pada Design System Preview
const List<_ModalScenario> _scenarios = [
  _ModalScenario(
    name: 'Honda Beat',
    expectedValue: 'Honda Beat',
    renderingId: 'SCL-37',
    interactionId: 'SCL-43',
    isAppCard: true,
  ),
  _ModalScenario(
    name: 'Pendapatan Bersih',
    expectedValue: 'Rp130.000',
    renderingId: 'SCL-38',
    interactionId: 'SCL-44',
  ),
  _ModalScenario(
    name: 'Pendapatan',
    expectedValue: 'Rp150.000',
    renderingId: 'SCL-39',
    interactionId: 'SCL-45',
  ),
  _ModalScenario(
    name: 'Pengeluaran',
    expectedValue: 'Rp35.000',
    renderingId: 'SCL-40',
    interactionId: 'SCL-46',
  ),
  _ModalScenario(
    name: 'Tip Customer',
    expectedValue: 'Rp15.000',
    renderingId: 'SCL-41',
    interactionId: 'SCL-47',
  ),
  _ModalScenario(
    name: 'Service Motor',
    expectedValue: '7 Hari',
    renderingId: 'SCL-42',
    interactionId: 'SCL-48',
  ),
];

// Menyelesaikan animasi tanpa menunggu loading indicator
Future<void> _finishAnimation(WidgetTester tester) async {
  await tester.pump();

  for (var frame = 0; frame < 10; frame++) {
    await tester.pump(const Duration(milliseconds: 100));
  }

  await tester.pump();
  await tester.pump();
}

// Menyiapkan halaman preview dengan text scaling 200%
Future<void> _pumpScaledDesignSystem(
  WidgetTester tester,
  ThemeMode themeMode,
) async {
  await tester.binding.setSurfaceSize(_screenSize);

  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.binding.setSurfaceSize(null);
  });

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

  expect(find.byType(DesignSystemPage), findsOneWidget);
  expect(tester.takeException(), isNull);
}

// Mencari scrollable utama halaman preview
Finder _findPageScrollable() {
  return find
      .descendant(
        of: find.byType(ListView).first,
        matching: find.byType(Scrollable),
      )
      .first;
}

// Mencari kartu interaktif sesuai skenario
Finder _findCard(_ModalScenario scenario) {
  if (scenario.isAppCard) {
    return find.ancestor(
      of: find.text(scenario.name),
      matching: find.byWidgetPredicate(
        (widget) => widget is AppCard && widget.onTap != null,
      ),
    );
  }

  return find.byWidgetPredicate(
    (widget) =>
        widget is BentoCard &&
        widget.title == scenario.name &&
        widget.onTap != null,
  );
}

// Menggulir halaman hingga widget tersedia
Future<void> _scrollToPageWidget(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      300,
      scrollable: _findPageScrollable(),
      maxScrolls: 300,
    );
  }

  expect(finder, findsOneWidget);

  await tester.ensureVisible(finder);
  await tester.pump();

  expect(tester.takeException(), isNull);
}

// Membuka modal dari kartu interaktif
Future<void> _openModal(WidgetTester tester, _ModalScenario scenario) async {
  expect(find.byType(BottomSheet), findsNothing);

  if (scenario.isAppCard) {
    await _scrollToPageWidget(tester, find.text('Lihat detail kendaraan'));
  }

  final card = _findCard(scenario);

  await _scrollToPageWidget(tester, card);

  final touchTarget = find.descendant(
    of: card,
    matching: find.byWidgetPredicate(
      (widget) => widget is InkWell && widget.onTap != null,
    ),
  );

  expect(touchTarget, findsOneWidget);

  await tester.ensureVisible(touchTarget);
  await tester.pump();

  expect(touchTarget.hitTestable(), findsOneWidget);

  await tester.tap(touchTarget);
  await _finishAnimation(tester);

  expect(find.byType(BottomSheet), findsOneWidget);
  expect(find.byType(CardDetailPreview), findsOneWidget);
  expect(tester.takeException(), isNull);
}

// Mencari teks hanya di dalam modal aktif
Finder _findModalText(String text) {
  return find.descendant(
    of: find.byType(CardDetailPreview),
    matching: find.text(text),
  );
}

// Memastikan text scaling diwariskan ke modal
void _expectTextScale(WidgetTester tester, Finder finder) {
  expect(finder, findsOneWidget);

  final context = tester.element(finder);
  final scaler = MediaQuery.textScalerOf(context);

  expect(scaler.scale(14), closeTo(28, 0.001));
  expect(scaler.scale(28), closeTo(56, 0.001));
}

// Memastikan teks dapat dirender tanpa truncation
void _expectReadableText(
  WidgetTester tester,
  Finder finder,
  String description,
) {
  expect(finder, findsOneWidget);

  _expectTextScale(tester, finder);

  final paragraph = tester.renderObject<RenderParagraph>(finder);

  expect(paragraph.hasSize, isTrue);
  expect(paragraph.size.width, greaterThan(0));
  expect(paragraph.size.height, greaterThan(0));

  expect(
    paragraph.didExceedMaxLines,
    isFalse,
    reason: 'Teks "$description" tidak boleh terpotong.',
  );

  expect(tester.takeException(), isNull);
}

// Memeriksa seluruh teks yang tersedia dalam modal
void _expectAllModalText(
  WidgetTester tester,
  String themeName,
  String scenarioName,
) {
  final textFinder = find.descendant(
    of: find.byType(CardDetailPreview),
    matching: find.byType(Text),
  );

  final elements = textFinder.evaluate().toList();

  expect(elements, isNotEmpty);

  for (final element in elements) {
    final widget = element.widget as Text;

    final description = widget.data ?? widget.textSpan?.toPlainText() ?? '';

    if (description.isEmpty) {
      continue;
    }

    final renderObject = element.findRenderObject();

    expect(
      renderObject,
      isA<RenderParagraph>(),
      reason: 'RenderParagraph untuk "$description" harus tersedia.',
    );

    final paragraph = renderObject! as RenderParagraph;

    expect(paragraph.hasSize, isTrue);
    expect(paragraph.size.width, greaterThan(0));
    expect(paragraph.size.height, greaterThan(0));

    expect(
      paragraph.didExceedMaxLines,
      isFalse,
      reason: 'Teks "$description" tidak boleh terpotong.',
    );

    expect(paragraph.textScaler.scale(14), closeTo(28, 0.001));
  }

  debugPrint('$themeName - $scenarioName Text Widgets: ${elements.length}');

  debugPrint('$themeName - $scenarioName Text Rendering: PASS');

  expect(tester.takeException(), isNull);
}

// Memastikan konten modal sesuai kartu yang dipilih
void _expectModalContent(
  WidgetTester tester,
  _ModalScenario scenario,
  String themeName,
) {
  final modalFinder = find.byType(CardDetailPreview);

  expect(modalFinder, findsOneWidget);

  final modal = tester.widget<CardDetailPreview>(modalFinder);

  _expectTextScale(tester, modalFinder);

  expect(modal.title, isNotEmpty);
  expect(modal.value, isNotEmpty);
  expect(modal.subtitle, isNotEmpty);
  expect(modal.items, isNotEmpty);

  expect(_findModalText(scenario.expectedValue), findsWidgets);

  expect(_findModalText(modal.title), findsWidgets);
  expect(_findModalText(modal.subtitle), findsWidgets);

  // Memeriksa label dan nilai seluruh informasi detail
  for (final item in modal.items) {
    expect(_findModalText(item.label), findsWidgets);
    expect(_findModalText(item.value), findsWidgets);
  }

  _expectAllModalText(tester, themeName, scenario.name);

  debugPrint(
    '$themeName - ${scenario.name} Detail Items: '
    '${modal.items.length}',
  );

  debugPrint('$themeName - ${scenario.name} Content Verification: PASS');
}

// Mencari scrollable khusus konten bottom sheet
Finder _findModalScrollable() {
  return find.descendant(
    of: find.byType(CardDetailPreview),
    matching: find.byType(Scrollable),
  );
}

// Memeriksa ukuran dan batas modal pada layar
void _expectModalSize(
  WidgetTester tester,
  String themeName,
  String scenarioName,
) {
  final sheet = find.byType(BottomSheet);

  expect(sheet, findsOneWidget);

  final size = tester.getSize(sheet);
  final rect = tester.getRect(sheet);

  expect(size.width, greaterThan(0));
  expect(size.height, greaterThan(0));

  expect(size.width, lessThanOrEqualTo(_screenSize.width));
  expect(size.height, lessThanOrEqualTo(_screenSize.height));

  expect(rect.left, greaterThanOrEqualTo(-0.5));
  expect(rect.top, greaterThanOrEqualTo(-0.5));

  expect(rect.right, lessThanOrEqualTo(_screenSize.width + 0.5));

  expect(rect.bottom, lessThanOrEqualTo(_screenSize.height + 0.5));

  debugPrint(
    '$themeName - $scenarioName Bottom Sheet: '
    '${size.width.toStringAsFixed(1)} x '
    '${size.height.toStringAsFixed(1)} dp',
  );
}

// Menguji scrolling konten modal secara dua arah
Future<void> _verifyModalScrolling(
  WidgetTester tester,
  String themeName,
  String scenarioName,
) async {
  final scrollable = _findModalScrollable();

  expect(scrollable, findsOneWidget);

  final position = tester.state<ScrollableState>(scrollable).position;

  final maxExtent = position.maxScrollExtent;

  debugPrint(
    '$themeName - $scenarioName Scroll Extent: '
    '${maxExtent.toStringAsFixed(1)} dp',
  );

  // Konten pendek tidak diwajibkan memiliki scroll extent
  if (maxExtent <= 1.0) {
    debugPrint('$themeName - $scenarioName Content Fits Viewport: PASS');

    expect(tester.takeException(), isNull);
    return;
  }

  position.jumpTo(position.minScrollExtent);
  await tester.pump();

  var forwardSteps = 0;

  // Menggulir hingga akhir konten
  while (position.extentAfter > 1 && forwardSteps < 100) {
    final previousOffset = position.pixels;

    await tester.drag(scrollable, const Offset(0, -250));

    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();

    expect(
      position.pixels,
      greaterThan(previousOffset),
      reason: 'Modal harus dapat digulir ke bawah.',
    );

    expect(tester.takeException(), isNull);

    forwardSteps++;
  }

  expect(position.extentAfter, lessThanOrEqualTo(1));

  var backwardSteps = 0;

  // Menggulir kembali menuju awal konten
  while (position.extentBefore > 1 && backwardSteps < 100) {
    final previousOffset = position.pixels;

    await tester.drag(scrollable, const Offset(0, 250));

    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();

    expect(
      position.pixels,
      lessThan(previousOffset),
      reason: 'Modal harus dapat digulir ke atas.',
    );

    expect(tester.takeException(), isNull);

    backwardSteps++;
  }

  expect(position.extentBefore, lessThanOrEqualTo(1));

  debugPrint('$themeName - $scenarioName Forward Scroll: $forwardSteps');

  debugPrint('$themeName - $scenarioName Backward Scroll: $backwardSteps');

  debugPrint('$themeName - $scenarioName Bidirectional Scrolling: PASS');
}

// Mencari tombol Tutup pada modal aktif
Finder _findCloseButton() {
  final appButton = find.descendant(
    of: find.byType(CardDetailPreview),
    matching: find.byWidgetPredicate(
      (widget) => widget is AppButton && widget.label == 'Tutup',
    ),
  );

  return find.descendant(
    of: appButton,
    matching: find.byWidgetPredicate((widget) => widget is ButtonStyleButton),
  );
}

// Memastikan tombol Tutup dapat dijangkau pengguna
Future<Finder> _prepareCloseButton(
  WidgetTester tester,
  String themeName,
  String scenarioName,
) async {
  final closeButton = _findCloseButton();

  expect(closeButton, findsOneWidget);

  await tester.ensureVisible(closeButton);
  await tester.pump();

  expect(closeButton.hitTestable(), findsOneWidget);

  final size = tester.getSize(closeButton);

  expect(size.width, greaterThanOrEqualTo(_minimumTouchTarget));

  expect(size.height, greaterThanOrEqualTo(_minimumTouchTarget));

  final label = find.descendant(of: closeButton, matching: find.text('Tutup'));

  _expectReadableText(tester, label, 'Tutup');

  debugPrint(
    '$themeName - $scenarioName Close Button: '
    '${size.width.toStringAsFixed(1)} x '
    '${size.height.toStringAsFixed(1)} dp',
  );

  return closeButton;
}

// Menghasilkan lima titik sentuhan tombol
List<Offset> _getTouchPoints(Rect rect) {
  return [
    rect.center,
    Offset(rect.center.dx, rect.top + _edgeInset),
    Offset(rect.center.dx, rect.bottom - _edgeInset),
    Offset(rect.left + _edgeInset, rect.center.dy),
    Offset(rect.right - _edgeInset, rect.center.dy),
  ];
}

// Memastikan modal tertutup dan halaman utama tetap tersedia
void _expectModalClosed(WidgetTester tester) {
  expect(find.byType(BottomSheet), findsNothing);
  expect(find.byType(CardDetailPreview), findsNothing);
  expect(find.byType(DesignSystemPage), findsOneWidget);
  expect(tester.takeException(), isNull);
}

// Membersihkan widget setelah pengujian
Future<void> _disposeWidget(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();

  expect(tester.takeException(), isNull);
}

void main() {
  group('TXT-06 Modal & Bottom Sheet Accessibility', () {
    for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
      final themeName = themeMode == ThemeMode.light
          ? 'Light Mode'
          : 'Dark Mode';

      // Pengujian rendering seluruh modal
      for (final scenario in _scenarios) {
        testWidgets('${scenario.renderingId} '
            '${scenario.name} Detail Rendering - $themeName', (tester) async {
          await _pumpScaledDesignSystem(tester, themeMode);

          await _openModal(tester, scenario);

          final modalContext = tester.element(find.byType(CardDetailPreview));

          final expectedBrightness = themeMode == ThemeMode.light
              ? Brightness.light
              : Brightness.dark;

          expect(Theme.of(modalContext).brightness, expectedBrightness);

          _expectModalSize(tester, themeName, scenario.name);

          _expectModalContent(tester, scenario, themeName);

          await _verifyModalScrolling(tester, themeName, scenario.name);

          final closeButton = await _prepareCloseButton(
            tester,
            themeName,
            scenario.name,
          );

          await tester.tap(closeButton);
          await _finishAnimation(tester);

          _expectModalClosed(tester);

          debugPrint(
            '$themeName - ${scenario.name} '
            'Rendering Verification: PASS',
          );

          await _disposeWidget(tester);
        });
      }

      // Pengujian interaksi lima titik pada tombol Tutup
      for (final scenario in _scenarios) {
        testWidgets('${scenario.interactionId} '
            '${scenario.name} Detail Interaction - $themeName', (tester) async {
          await _pumpScaledDesignSystem(tester, themeMode);

          var successfulInteractions = 0;

          for (var index = 0; index < 5; index++) {
            await _openModal(tester, scenario);

            final closeButton = await _prepareCloseButton(
              tester,
              themeName,
              scenario.name,
            );

            final rect = tester.getRect(closeButton);
            final touchPoints = _getTouchPoints(rect);

            await tester.tapAt(touchPoints[index]);
            await _finishAnimation(tester);

            _expectModalClosed(tester);

            successfulInteractions++;

            debugPrint(
              '$themeName - ${scenario.name} '
              'Close Touch Point ${index + 1}: PASS',
            );
          }

          expect(successfulInteractions, 5);

          debugPrint(
            '$themeName - ${scenario.name} '
            'Close Interaction: 5/5 PASS',
          );

          await _disposeWidget(tester);
        });
      }
    }
  });
}
