import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rideon/dev/design_system/pages/design_system_page.dart';
import 'package:rideon/dev/design_system/widgets/preview_section.dart';

import 'responsive_test_helper.dart';

// Toleransi pengukuran posisi scroll
const double _scrollTolerance = 0.5;

// Memastikan halaman menggunakan ukuran viewport yang benar
void _verifyViewportGeometry(WidgetTester tester, ResponsiveViewport viewport) {
  final scaffold = find
      .descendant(
        of: find.byType(DesignSystemPage),
        matching: find.byType(Scaffold),
      )
      .first;

  expect(scaffold, findsOneWidget);

  final scaffoldSize = tester.getSize(scaffold);

  expect(scaffoldSize.width, closeTo(viewport.width, 0.01));

  expect(scaffoldSize.height, closeTo(viewport.height, 0.01));
}

// Memastikan layout utama berada dalam batas layar
void _verifyInitialLayout(WidgetTester tester, ResponsiveViewport viewport) {
  final page = find.byType(DesignSystemPage);
  final appBar = find.byType(AppBar);
  final listView = responsivePageList();
  final brand = find.text('RIDEON').first;

  expect(page, findsOneWidget);
  expect(appBar, findsOneWidget);
  expect(listView, findsOneWidget);
  expect(find.text('Design System'), findsOneWidget);
  expect(brand, findsOneWidget);

  expectHorizontalBounds(tester, appBar, minX: 0, maxX: viewport.width);

  expectHorizontalBounds(tester, listView, minX: 0, maxX: viewport.width);

  expectHorizontalBounds(tester, brand, minX: 0, maxX: viewport.width);

  final listRect = tester.getRect(listView);

  expect(listRect.top, greaterThanOrEqualTo(0));

  expect(listRect.bottom, lessThanOrEqualTo(viewport.height + 0.5));

  expect(listRect.height, greaterThan(0));
}

// Memastikan halaman menggunakan scrolling vertikal
void _verifyScrollConfiguration(WidgetTester tester) {
  final listView = tester.widget<ListView>(responsivePageList());

  expect(listView.scrollDirection, Axis.vertical);

  final position = responsiveScrollPosition(tester);

  expect(position.hasContentDimensions, isTrue);

  expect(
    position.maxScrollExtent,
    greaterThan(position.minScrollExtent),
    reason: 'Halaman Design System harus dapat di-scroll.',
  );
}

// Memeriksa section yang sedang dibangun pada viewport
void _verifyVisibleSections(WidgetTester tester, ResponsiveViewport viewport) {
  final listRect = tester.getRect(responsivePageList());

  final sections = find.byType(PreviewSection);

  for (var index = 0; index < sections.evaluate().length; index++) {
    final finder = sections.at(index);
    final rect = tester.getRect(finder);

    // Memeriksa section yang beririsan dengan viewport
    if (rect.bottom > listRect.top && rect.top < listRect.bottom) {
      expectHorizontalBounds(tester, finder, minX: 0, maxX: viewport.width);
    }
  }
}

// Menstabilkan posisi scroll berdasarkan extent terbaru
Future<int> _stabilizeScrollExtent(
  WidgetTester tester,
  ResponsiveViewport viewport,
) async {
  const maxAttempts = 20;
  const requiredStableFrames = 3;

  var stableFrames = 0;
  var corrections = 0;

  for (var attempt = 0; attempt < maxAttempts; attempt++) {
    final position = responsiveScrollPosition(tester);

    final previousExtent = position.maxScrollExtent;
    final previousOffset = position.pixels;

    final difference = (previousOffset - previousExtent).abs();

    // Mengoreksi offset yang melewati atau belum mencapai extent
    if (difference > _scrollTolerance) {
      debugPrint(
        '[SCROLL CORRECTION] '
        '${viewport.description} | '
        'Offset: ${previousOffset.toStringAsFixed(2)} | '
        'Extent: ${previousExtent.toStringAsFixed(2)} | '
        'Difference: ${difference.toStringAsFixed(2)}',
      );

      position.jumpTo(previousExtent);

      corrections++;
      stableFrames = 0;
    }

    await finishResponsiveFrame(tester);

    expectNoResponsiveException(
      tester,
      reason:
          'Layout exception saat stabilisasi scroll '
          '${viewport.description}.',
    );

    _verifyVisibleSections(tester, viewport);

    // Membaca ulang extent setelah proses layout
    final updatedPosition = responsiveScrollPosition(tester);

    final updatedExtent = updatedPosition.maxScrollExtent;

    final updatedOffset = updatedPosition.pixels;

    final extentDifference = (updatedExtent - previousExtent).abs();

    final offsetDifference = (updatedOffset - updatedExtent).abs();

    // Memastikan extent dan offset stabil
    final isStable =
        extentDifference <= _scrollTolerance &&
        offsetDifference <= _scrollTolerance;

    if (isStable) {
      stableFrames++;
    } else {
      stableFrames = 0;
    }

    if (stableFrames >= requiredStableFrames) {
      debugPrint(
        '[SCROLL STABLE] '
        '${viewport.description} | '
        'Offset: ${updatedOffset.toStringAsFixed(2)} | '
        'Extent: ${updatedExtent.toStringAsFixed(2)} | '
        'Corrections: $corrections | '
        'Stable frames: $stableFrames',
      );

      return corrections;
    }
  }

  fail(
    'Scroll extent gagal stabil setelah '
    '$maxAttempts percobaan pada '
    '${viewport.description}.',
  );
}

// Menelusuri seluruh halaman secara bertahap
Future<int> _verifyFullPageScrolling(
  WidgetTester tester,
  ResponsiveViewport viewport,
) async {
  final initialPosition = responsiveScrollPosition(tester);

  expect(
    initialPosition.pixels,
    closeTo(initialPosition.minScrollExtent, _scrollTolerance),
  );

  var scrollSteps = 0;

  const maxSteps = 250;

  // Menggunakan langkah 55% dari tinggi area scroll
  final scrollDelta = tester.getSize(responsivePageList()).height * 0.55;

  expect(scrollDelta, greaterThan(0));

  _verifyVisibleSections(tester, viewport);

  // Memeriksa layout pada setiap perpindahan viewport
  while (scrollSteps < maxSteps) {
    final position = responsiveScrollPosition(tester);

    final currentOffset = position.pixels;
    final currentExtent = position.maxScrollExtent;

    final remainingDistance = currentExtent - currentOffset;

    // Menghentikan penelusuran sebelum stabilisasi akhir
    if (remainingDistance <= _scrollTolerance) {
      break;
    }

    final previousOffset = currentOffset;

    final nextOffset = (previousOffset + scrollDelta)
        .clamp(position.minScrollExtent, currentExtent)
        .toDouble();

    position.jumpTo(nextOffset);

    await finishResponsiveFrame(tester);

    expectNoResponsiveException(
      tester,
      reason:
          'Layout exception pada ${viewport.description}, '
          'scroll step ${scrollSteps + 1}.',
    );

    _verifyVisibleSections(tester, viewport);

    scrollSteps++;

    final updatedPosition = responsiveScrollPosition(tester);

    // Memastikan posisi scroll bergerak maju
    expect(
      updatedPosition.pixels,
      greaterThan(previousOffset),
      reason: 'Posisi scroll harus bergerak maju.',
    );
  }

  expect(
    scrollSteps,
    lessThan(maxSteps),
    reason: 'Scroll harus mencapai akhir halaman.',
  );

  // Menstabilkan extent sebelum memeriksa posisi akhir
  final corrections = await _stabilizeScrollExtent(tester, viewport);

  final finalPosition = responsiveScrollPosition(tester);

  expect(
    finalPosition.pixels,
    closeTo(finalPosition.maxScrollExtent, _scrollTolerance),
    reason:
        'Halaman harus mencapai scroll extent terakhir '
        'setelah stabilisasi.',
  );

  expect(
    finalPosition.outOfRange,
    isFalse,
    reason: 'Posisi scroll tidak boleh di luar batas.',
  );

  // Memastikan footer dapat dijangkau
  final footer = find.text('Development Preview Only');

  expect(footer, findsOneWidget);

  final footerRect = tester.getRect(footer);
  final listRect = tester.getRect(responsivePageList());

  expectHorizontalBounds(tester, footer, minX: 0, maxX: viewport.width);

  expect(footerRect.top, greaterThanOrEqualTo(listRect.top - _scrollTolerance));

  expect(
    footerRect.bottom,
    lessThanOrEqualTo(listRect.bottom + _scrollTolerance),
  );

  debugPrint(
    '[FOOTER VERIFIED] '
    '${viewport.description} | '
    'Scroll steps: $scrollSteps | '
    'Extent corrections: $corrections',
  );

  // Mengembalikan halaman ke posisi awal
  await resetResponsiveScroll(tester);

  final restoredPosition = responsiveScrollPosition(tester);

  expect(
    restoredPosition.pixels,
    closeTo(restoredPosition.minScrollExtent, _scrollTolerance),
  );

  expect(restoredPosition.outOfRange, isFalse);

  expect(find.text('RIDEON'), findsWidgets);

  expectNoResponsiveException(tester);

  return scrollSteps;
}

void main() {
  group('RSP-02 Responsive Viewport Baseline', () {
    // Menjalankan seluruh kombinasi viewport dan tema
    for (final viewport in responsiveViewports) {
      for (final themeMode in responsiveThemeModes) {
        final themeName = responsiveThemeName(themeMode);

        final testLabel = '${viewport.description} - $themeName';

        // RPV-01: Verifikasi viewport dan tema
        testWidgets('RPV-01 Viewport Size & Theme - $testLabel', (
          tester,
        ) async {
          try {
            await pumpResponsiveDesignSystem(
              tester,
              size: viewport.size,
              themeMode: themeMode,
            );

            expectResponsiveViewport(tester, viewport.size);

            expectResponsiveTheme(tester, themeMode);

            _verifyViewportGeometry(tester, viewport);

            final context = tester.element(find.byType(DesignSystemPage));

            final textScaler = MediaQuery.textScalerOf(context);

            expect(textScaler.scale(16), closeTo(16, 0.001));

            expectNoResponsiveException(tester);

            debugPrint(
              '[PASS] RPV-01 | $testLabel | '
              'Viewport: ${viewport.width.toInt()}x'
              '${viewport.height.toInt()} | '
              'Brightness: '
              '${responsiveBrightness(themeMode).name}',
            );
          } finally {
            await disposeResponsiveWidget(tester);
          }
        });

        // RPV-02: Verifikasi layout awal
        testWidgets('RPV-02 Initial Layout & Bounds - $testLabel', (
          tester,
        ) async {
          try {
            await pumpResponsiveDesignSystem(
              tester,
              size: viewport.size,
              themeMode: themeMode,
            );

            _verifyInitialLayout(tester, viewport);

            _verifyScrollConfiguration(tester);

            _verifyVisibleSections(tester, viewport);

            expectNoResponsiveException(tester);

            final listRect = tester.getRect(responsivePageList());

            debugPrint(
              '[PASS] RPV-02 | $testLabel | '
              'List width: '
              '${listRect.width.toStringAsFixed(1)} | '
              'List height: '
              '${listRect.height.toStringAsFixed(1)}',
            );
          } finally {
            await disposeResponsiveWidget(tester);
          }
        });

        // RPV-03: Verifikasi scrolling seluruh halaman
        testWidgets('RPV-03 Full Page Scrolling - $testLabel', (tester) async {
          try {
            await pumpResponsiveDesignSystem(
              tester,
              size: viewport.size,
              themeMode: themeMode,
            );

            _verifyScrollConfiguration(tester);

            expectNoResponsiveException(tester);

            final scrollSteps = await _verifyFullPageScrolling(
              tester,
              viewport,
            );

            debugPrint(
              '[PASS] RPV-03 | $testLabel | '
              'Scroll steps: $scrollSteps | '
              'Footer reachable | Scroll restored | '
              'No layout exception',
            );
          } finally {
            await disposeResponsiveWidget(tester);
          }
        });
      }
    }
  });
}
