import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rideon/core/theme/app_spacing.dart';
import 'package:rideon/dev/design_system/widgets/color_swatch.dart';
import 'package:rideon/shared/widgets/bento_card.dart';

import 'responsive_test_helper.dart';

// Konfigurasi responsive grid
const double _paletteBreakpoint = 600.0;
const double _bentoBreakpoint = 320.0;
const double _geometryTolerance = 0.5;
const double _boundaryTolerance = 0.01;
const double _expectedPagePadding = 20.0;
const double _expectedGridSpacing = 12.0;

const int _paletteItemCount = 20;
const int _bentoItemCount = 4;

// Daftar judul BentoCard
const List<String> _bentoGridTitles = [
  'Pendapatan',
  'Pengeluaran',
  'Tip Customer',
  'Service Motor',
];

// Daftar variant BentoCard
const List<BentoCardVariant> _bentoGridVariants = [
  BentoCardVariant.income,
  BentoCardVariant.expense,
  BentoCardVariant.tip,
  BentoCardVariant.service,
];

// Model skenario pengujian breakpoint
class _GridBoundaryScenario {
  final String id;
  final String name;
  final Size size;
  final double contentWidth;
  final int columns;
  final int rows;
  final double itemWidth;

  const _GridBoundaryScenario({
    required this.id,
    required this.name,
    required this.size,
    required this.contentWidth,
    required this.columns,
    required this.rows,
    required this.itemWidth,
  });

  String get description =>
      '$id $name (${size.width.toInt()}x${size.height.toInt()})';
}

// Skenario breakpoint BentoCard
const List<_GridBoundaryScenario> _bentoBoundaryCases = [
  _GridBoundaryScenario(
    id: 'BB-01',
    name: 'Below Breakpoint',
    size: Size(359, 800),
    contentWidth: 319,
    columns: 1,
    rows: 4,
    itemWidth: 319,
  ),
  _GridBoundaryScenario(
    id: 'BB-02',
    name: 'Exact Breakpoint',
    size: Size(360, 800),
    contentWidth: 320,
    columns: 2,
    rows: 2,
    itemWidth: 154,
  ),
  _GridBoundaryScenario(
    id: 'BB-03',
    name: 'Above Breakpoint',
    size: Size(361, 800),
    contentWidth: 321,
    columns: 2,
    rows: 2,
    itemWidth: 154.5,
  ),
];

// Skenario breakpoint color palette
const List<_GridBoundaryScenario> _paletteBoundaryCases = [
  _GridBoundaryScenario(
    id: 'PB-01',
    name: 'Below Breakpoint',
    size: Size(639, 800),
    contentWidth: 599,
    columns: 2,
    rows: 10,
    itemWidth: 293.5,
  ),
  _GridBoundaryScenario(
    id: 'PB-02',
    name: 'Exact Breakpoint',
    size: Size(640, 800),
    contentWidth: 600,
    columns: 4,
    rows: 5,
    itemWidth: 141,
  ),
  _GridBoundaryScenario(
    id: 'PB-03',
    name: 'Above Breakpoint',
    size: Size(641, 800),
    contentWidth: 601,
    columns: 4,
    rows: 5,
    itemWidth: 141.25,
  ),
];

// Expected width kartu full width
final Map<double, double> _fullWidthExpectedWidths =
    Map<double, double>.unmodifiable({
      320.0: 280.0,
      360.0: 320.0,
      393.0: 353.0,
      430.0: 390.0,
      768.0: 728.0,
    });

// Mencari Wrap color palette
Finder _findPaletteGrid() {
  return find.ancestor(
    of: find.byType(ColorSwatchPreview).first,
    matching: find.byType(Wrap),
  );
}

// Mencari seluruh color swatch dalam grid
Finder _findPaletteItems(Finder gridFinder) {
  return find.descendant(
    of: gridFinder,
    matching: find.byType(ColorSwatchPreview),
  );
}

// Mencari BentoCard berdasarkan judul dan variant
Finder _findBentoCard(String title, BentoCardVariant variant) {
  return find.byWidgetPredicate(
    (widget) =>
        widget is BentoCard &&
        widget.title == title &&
        widget.variant == variant,
    description: 'BentoCard "$title"',
  );
}

// Mencari Wrap BentoCard grid
Finder _findBentoGrid() {
  return find.ancestor(
    of: _findBentoCard('Pendapatan', BentoCardVariant.income),
    matching: find.byType(Wrap),
  );
}

// Mencari seluruh BentoCard dalam grid
Finder _findBentoItems(Finder gridFinder) {
  return find.descendant(of: gridFinder, matching: find.byType(BentoCard));
}

// Memastikan design token sesuai kontrak
void _verifyGeometryTokens() {
  expect(
    AppSpacing.pagePadding,
    _expectedPagePadding,
    reason: 'Page padding harus tetap 20 dp.',
  );

  expect(
    AppSpacing.md,
    _expectedGridSpacing,
    reason: 'Grid spacing harus tetap 12 dp.',
  );
}

// Memastikan seluruh color swatch memiliki Wrap yang sama
void _verifySharedPaletteAncestor(Finder gridFinder) {
  final allSwatches = find.byType(ColorSwatchPreview);

  expect(allSwatches, findsNWidgets(_paletteItemCount));

  final expectedAncestor = gridFinder.evaluate().single;

  for (var index = 0; index < _paletteItemCount; index++) {
    final ancestor = find.ancestor(
      of: allSwatches.at(index),
      matching: find.byType(Wrap),
    );

    expect(
      ancestor,
      findsOneWidget,
      reason: 'Color swatch harus memiliki satu Wrap.',
    );

    expect(
      ancestor.evaluate().single,
      same(expectedAncestor),
      reason: 'Seluruh color swatch harus menggunakan Wrap yang sama.',
    );
  }
}

// Memastikan seluruh BentoCard memiliki Wrap yang sama
void _verifySharedBentoAncestor(Finder gridFinder) {
  final expectedAncestor = gridFinder.evaluate().single;

  for (var index = 0; index < _bentoItemCount; index++) {
    final cardFinder = _findBentoCard(
      _bentoGridTitles[index],
      _bentoGridVariants[index],
    );

    expect(
      cardFinder,
      findsOneWidget,
      reason: '${_bentoGridTitles[index]} harus tersedia.',
    );

    final ancestor = find.ancestor(of: cardFinder, matching: find.byType(Wrap));

    expect(ancestor, findsOneWidget);

    expect(
      ancestor.evaluate().single,
      same(expectedAncestor),
      reason: 'Seluruh BentoCard harus menggunakan Wrap yang sama.',
    );
  }
}

// Menghitung jumlah kolom berdasarkan posisi horizontal
int _countColumns(List<Rect> rectangles) {
  final positions = <double>[];

  for (final rect in rectangles) {
    final exists = positions.any(
      (position) => (position - rect.left).abs() <= _geometryTolerance,
    );

    if (!exists) {
      positions.add(rect.left);
    }
  }

  return positions.length;
}

// Mengelompokkan item berdasarkan posisi baris
List<List<Rect>> _groupRows(List<Rect> rectangles) {
  final rows = <List<Rect>>[];

  for (final rect in rectangles) {
    final rowIndex = rows.indexWhere(
      (row) => (row.first.top - rect.top).abs() <= _geometryTolerance,
    );

    if (rowIndex == -1) {
      rows.add([rect]);
    } else {
      rows[rowIndex].add(rect);
    }
  }

  rows.sort((first, second) => first.first.top.compareTo(second.first.top));

  for (final row in rows) {
    row.sort((first, second) => first.left.compareTo(second.left));
  }

  return rows;
}

// Memastikan konfigurasi Wrap sesuai design token
void _verifyWrapConfiguration(
  WidgetTester tester,
  Finder gridFinder, {
  double tolerance = _geometryTolerance,
}) {
  final wrap = tester.widget<Wrap>(gridFinder);

  expect(wrap.direction, Axis.horizontal);

  expect(wrap.spacing, closeTo(_expectedGridSpacing, tolerance));

  expect(wrap.runSpacing, closeTo(_expectedGridSpacing, tolerance));
}

// Memastikan grid mengikuti batas content width
void _verifyGridBounds({
  required Rect gridRect,
  required Size viewportSize,
  required String itemName,
  double tolerance = _geometryTolerance,
}) {
  final expectedContentWidth = viewportSize.width - AppSpacing.pagePadding * 2;

  expect(
    gridRect.isFinite,
    isTrue,
    reason: '$itemName grid harus memiliki posisi valid.',
  );

  expect(gridRect.height, greaterThan(0));

  expect(
    gridRect.width,
    closeTo(expectedContentWidth, tolerance),
    reason: 'Lebar $itemName grid tidak sesuai.',
  );

  expect(
    gridRect.left,
    closeTo(AppSpacing.pagePadding, tolerance),
    reason: 'Batas kiri $itemName grid tidak sesuai.',
  );

  expect(
    gridRect.right,
    closeTo(viewportSize.width - AppSpacing.pagePadding, tolerance),
    reason: 'Batas kanan $itemName grid tidak sesuai.',
  );
}

// Memastikan ukuran dan batas setiap item valid
void _verifyItemBounds({
  required List<Rect> rectangles,
  required Rect gridRect,
  required double expectedItemWidth,
  required String itemName,
  double tolerance = _geometryTolerance,
}) {
  for (var index = 0; index < rectangles.length; index++) {
    final rect = rectangles[index];

    expect(
      rect.isFinite,
      isTrue,
      reason: '$itemName ${index + 1} harus memiliki posisi valid.',
    );

    expect(
      rect.width,
      closeTo(expectedItemWidth, tolerance),
      reason: 'Lebar $itemName ${index + 1} tidak sesuai.',
    );

    expect(
      rect.height,
      greaterThan(0),
      reason: 'Tinggi $itemName harus lebih dari nol.',
    );

    expect(
      rect.left,
      greaterThanOrEqualTo(gridRect.left - tolerance),
      reason: '$itemName melewati batas kiri grid.',
    );

    expect(
      rect.right,
      lessThanOrEqualTo(gridRect.right + tolerance),
      reason: '$itemName melewati batas kanan grid.',
    );

    expect(
      rect.top,
      greaterThanOrEqualTo(gridRect.top - tolerance),
      reason: '$itemName melewati batas atas grid.',
    );

    expect(
      rect.bottom,
      lessThanOrEqualTo(gridRect.bottom + tolerance),
      reason: '$itemName melewati batas bawah grid.',
    );
  }
}

// Memastikan jumlah baris, posisi kolom, dan spacing
void _verifyRows({
  required List<List<Rect>> rows,
  required Rect gridRect,
  required int expectedColumns,
  required int expectedItemCount,
  required double expectedItemWidth,
  required String itemName,
  double tolerance = _geometryTolerance,
}) {
  final expectedRows = (expectedItemCount / expectedColumns).ceil();

  expect(
    rows.length,
    expectedRows,
    reason: 'Jumlah baris $itemName tidak sesuai.',
  );

  for (var rowIndex = 0; rowIndex < rows.length; rowIndex++) {
    final row = rows[rowIndex];

    final remainingItems = expectedItemCount - rowIndex * expectedColumns;

    final expectedItemsInRow = remainingItems >= expectedColumns
        ? expectedColumns
        : remainingItems;

    expect(
      row.length,
      expectedItemsInRow,
      reason: 'Jumlah item pada baris tidak sesuai.',
    );

    // Memastikan posisi horizontal setiap kolom
    for (var columnIndex = 0; columnIndex < row.length; columnIndex++) {
      final expectedLeft =
          gridRect.left + columnIndex * (expectedItemWidth + AppSpacing.md);

      expect(
        row[columnIndex].left,
        closeTo(expectedLeft, tolerance),
        reason: 'Posisi kolom $itemName tidak konsisten.',
      );
    }

    // Memastikan horizontal spacing antaritem
    for (var columnIndex = 1; columnIndex < row.length; columnIndex++) {
      final horizontalSpacing =
          row[columnIndex].left - row[columnIndex - 1].right;

      expect(
        horizontalSpacing,
        closeTo(AppSpacing.md, tolerance),
        reason: 'Horizontal spacing $itemName tidak sesuai.',
      );
    }

    // Memastikan vertical spacing antarbaris
    if (rowIndex > 0) {
      final previousBottom = rows[rowIndex - 1]
          .map((rect) => rect.bottom)
          .reduce((first, second) {
            return first > second ? first : second;
          });

      final verticalSpacing = row.first.top - previousBottom;

      expect(
        verticalSpacing,
        closeTo(AppSpacing.md, tolerance),
        reason: 'Vertical spacing $itemName tidak sesuai.',
      );
    }
  }
}

// Memastikan tidak ada item yang saling bertumpuk
void _verifyNoOverlap(List<Rect> rectangles, {required String itemName}) {
  for (var first = 0; first < rectangles.length; first++) {
    for (var second = first + 1; second < rectangles.length; second++) {
      expect(
        rectangles[first].overlaps(rectangles[second]),
        isFalse,
        reason:
            '$itemName ${first + 1} dan '
            '${second + 1} tidak boleh bertumpuk.',
      );
    }
  }
}

// Memastikan urutan visual sesuai urutan widget
void _verifyVisualOrder({
  required List<Rect> rectangles,
  required List<List<Rect>> rows,
  required int expectedItemCount,
  required String itemName,
}) {
  final visualOrder = rows.expand((row) => row).toList();

  expect(visualOrder.length, expectedItemCount);

  for (var index = 0; index < rectangles.length; index++) {
    expect(
      rectangles[index],
      visualOrder[index],
      reason: 'Urutan visual $itemName tidak sesuai.',
    );
  }
}

// Memastikan judul dan variant BentoCard sesuai
void _verifyBentoItemOrder({
  required WidgetTester tester,
  required Finder itemFinder,
  required List<Rect> rectangles,
  required List<List<Rect>> rows,
}) {
  for (var index = 0; index < _bentoItemCount; index++) {
    final card = tester.widget<BentoCard>(itemFinder.at(index));

    expect(
      card.title,
      _bentoGridTitles[index],
      reason: 'Urutan judul BentoCard tidak sesuai.',
    );

    expect(
      card.variant,
      _bentoGridVariants[index],
      reason: 'Urutan variant BentoCard tidak sesuai.',
    );
  }

  _verifyVisualOrder(
    rectangles: rectangles,
    rows: rows,
    expectedItemCount: _bentoItemCount,
    itemName: 'BentoCard',
  );
}

// Memastikan setiap baris memenuhi content width
void _verifyFullRowWidths({
  required List<List<Rect>> rows,
  required Rect gridRect,
  required int expectedColumns,
  required double expectedContentWidth,
  required String itemName,
}) {
  for (var rowIndex = 0; rowIndex < rows.length; rowIndex++) {
    final row = rows[rowIndex];

    expect(row.length, expectedColumns);

    expect(
      row.first.left,
      closeTo(gridRect.left, _boundaryTolerance),
      reason: 'Baris harus dimulai dari batas kiri grid.',
    );

    expect(
      row.last.right,
      closeTo(gridRect.right, _boundaryTolerance),
      reason: 'Baris harus mencapai batas kanan grid.',
    );

    final totalItemWidth = row.fold<double>(
      0,
      (total, rect) => total + rect.width,
    );

    final totalSpacing = (row.length - 1) * _expectedGridSpacing;

    expect(
      totalItemWidth + totalSpacing,
      closeTo(expectedContentWidth, _boundaryTolerance),
      reason: 'Lebar $itemName dan spacing tidak sesuai.',
    );
  }
}

// Memverifikasi geometry color palette
Future<void> _verifyPaletteGrid(
  WidgetTester tester, {
  required Size viewportSize,
  required int expectedColumns,
}) async {
  final firstSwatch = find.byType(ColorSwatchPreview).first;

  await scrollToResponsiveWidget(tester, firstSwatch);

  final gridFinder = _findPaletteGrid();

  expect(
    gridFinder,
    findsOneWidget,
    reason: 'Color palette harus memiliki satu Wrap.',
  );

  final itemFinder = _findPaletteItems(gridFinder);

  expect(
    itemFinder,
    findsNWidgets(_paletteItemCount),
    reason: 'Seluruh color swatch harus berhasil dirender.',
  );

  _verifySharedPaletteAncestor(gridFinder);

  debugPrint(
    '[PALETTE ANCESTOR] '
    'Unique Wrap: 1 | '
    'Shared ancestor: PASS | '
    'Swatches: $_paletteItemCount',
  );

  final gridRect = tester.getRect(gridFinder);

  _verifyGridBounds(
    gridRect: gridRect,
    viewportSize: viewportSize,
    itemName: 'Color swatch',
  );

  final expectedContentWidth = viewportSize.width - AppSpacing.pagePadding * 2;

  final expectedItemWidth =
      (expectedContentWidth - (expectedColumns - 1) * AppSpacing.md) /
      expectedColumns;

  final rectangles = List<Rect>.generate(
    _paletteItemCount,
    (index) => tester.getRect(itemFinder.at(index)),
  );

  final actualColumns = _countColumns(rectangles);
  final rows = _groupRows(rectangles);

  expect(
    actualColumns,
    expectedColumns,
    reason: 'Jumlah kolom color palette tidak sesuai.',
  );

  _verifyItemBounds(
    rectangles: rectangles,
    gridRect: gridRect,
    expectedItemWidth: expectedItemWidth,
    itemName: 'Color swatch',
  );

  _verifyRows(
    rows: rows,
    gridRect: gridRect,
    expectedColumns: expectedColumns,
    expectedItemCount: _paletteItemCount,
    expectedItemWidth: expectedItemWidth,
    itemName: 'Color swatch',
  );

  _verifyNoOverlap(rectangles, itemName: 'Color swatch');

  expectNoResponsiveException(
    tester,
    reason: 'Color palette tidak boleh mengalami layout exception.',
  );

  debugPrint(
    '[PALETTE GRID] '
    'Viewport: ${viewportSize.width.toInt()} dp | '
    'Content: ${gridRect.width.toStringAsFixed(2)} dp | '
    'Columns: $actualColumns | '
    'Rows: ${rows.length}',
  );

  debugPrint(
    '[PALETTE ITEMS] '
    'Count: ${rectangles.length} | '
    'Width: ${expectedItemWidth.toStringAsFixed(2)} dp | '
    'Spacing: ${AppSpacing.md} dp',
  );

  debugPrint(
    '[PALETTE BOUNDS] '
    'Horizontal bounds: PASS | '
    'Vertical bounds: PASS | '
    'Spacing: PASS | '
    'Overlap: NONE',
  );
}

// Memverifikasi geometry BentoCard grid
Future<void> _verifyBentoGrid(
  WidgetTester tester, {
  required Size viewportSize,
  required int expectedColumns,
}) async {
  final firstCard = _findBentoCard('Pendapatan', BentoCardVariant.income);

  await scrollToResponsiveWidget(tester, firstCard);

  expect(firstCard, findsOneWidget);

  final gridFinder = _findBentoGrid();

  expect(
    gridFinder,
    findsOneWidget,
    reason: 'BentoCard grid harus memiliki satu Wrap.',
  );

  final itemFinder = _findBentoItems(gridFinder);

  expect(
    itemFinder,
    findsNWidgets(_bentoItemCount),
    reason: 'Grid harus memiliki empat BentoCard.',
  );

  _verifySharedBentoAncestor(gridFinder);

  _verifyWrapConfiguration(tester, gridFinder);

  debugPrint(
    '[BENTO ANCESTOR] '
    'Unique Wrap: 1 | '
    'Shared ancestor: PASS | '
    'Cards: $_bentoItemCount',
  );

  final gridRect = tester.getRect(gridFinder);

  _verifyGridBounds(
    gridRect: gridRect,
    viewportSize: viewportSize,
    itemName: 'BentoCard',
  );

  final expectedContentWidth = viewportSize.width - AppSpacing.pagePadding * 2;

  final expectedItemWidth =
      (expectedContentWidth - (expectedColumns - 1) * AppSpacing.md) /
      expectedColumns;

  final rectangles = List<Rect>.generate(
    _bentoItemCount,
    (index) => tester.getRect(itemFinder.at(index)),
  );

  final actualColumns = _countColumns(rectangles);
  final rows = _groupRows(rectangles);

  expect(
    actualColumns,
    expectedColumns,
    reason: 'Jumlah kolom BentoCard tidak sesuai.',
  );

  _verifyItemBounds(
    rectangles: rectangles,
    gridRect: gridRect,
    expectedItemWidth: expectedItemWidth,
    itemName: 'BentoCard',
  );

  _verifyRows(
    rows: rows,
    gridRect: gridRect,
    expectedColumns: expectedColumns,
    expectedItemCount: _bentoItemCount,
    expectedItemWidth: expectedItemWidth,
    itemName: 'BentoCard',
  );

  _verifyNoOverlap(rectangles, itemName: 'BentoCard');

  _verifyBentoItemOrder(
    tester: tester,
    itemFinder: itemFinder,
    rectangles: rectangles,
    rows: rows,
  );

  // Menampilkan ukuran aktual setiap kartu
  for (var index = 0; index < _bentoItemCount; index++) {
    final rect = rectangles[index];

    debugPrint(
      '[BENTO CARD] '
      '${_bentoGridTitles[index]} | '
      'Width: ${rect.width.toStringAsFixed(2)} dp | '
      'Height: ${rect.height.toStringAsFixed(2)} dp',
    );
  }

  expectNoResponsiveException(
    tester,
    reason: 'BentoCard tidak boleh mengalami layout exception.',
  );

  debugPrint(
    '[BENTO GRID] '
    'Viewport: ${viewportSize.width.toInt()} dp | '
    'Content: ${gridRect.width.toStringAsFixed(2)} dp | '
    'Columns: $actualColumns | '
    'Rows: ${rows.length}',
  );

  debugPrint(
    '[BENTO ITEMS] '
    'Count: ${rectangles.length} | '
    'Width: ${expectedItemWidth.toStringAsFixed(2)} dp | '
    'Spacing: ${AppSpacing.md} dp',
  );

  debugPrint(
    '[BENTO ORDER] '
    'Titles: PASS | '
    'Variants: PASS | '
    'Visual order: PASS',
  );

  debugPrint(
    '[BENTO BOUNDS] '
    'Horizontal bounds: PASS | '
    'Vertical bounds: PASS | '
    'Spacing: PASS | '
    'Overlap: NONE',
  );
}

// Memverifikasi geometry pada batas breakpoint
void _verifyBoundaryGeometry({
  required WidgetTester tester,
  required Finder gridFinder,
  required Finder itemFinder,
  required _GridBoundaryScenario scenario,
  required int itemCount,
  required double breakpoint,
  required String itemName,
}) {
  _verifyGeometryTokens();

  expect(gridFinder, findsOneWidget);

  expect(itemFinder, findsNWidgets(itemCount));

  _verifyWrapConfiguration(tester, gridFinder, tolerance: _boundaryTolerance);

  final gridRect = tester.getRect(gridFinder);

  _verifyGridBounds(
    gridRect: gridRect,
    viewportSize: scenario.size,
    itemName: itemName,
    tolerance: _boundaryTolerance,
  );

  expect(
    gridRect.width,
    closeTo(scenario.contentWidth, _boundaryTolerance),
    reason: 'Content width breakpoint tidak sesuai.',
  );

  // Memastikan posisi terhadap breakpoint
  final boundaryDelta = gridRect.width - breakpoint;
  final expectedDelta = scenario.contentWidth - breakpoint;

  expect(boundaryDelta, closeTo(expectedDelta, _boundaryTolerance));

  if (expectedDelta < 0) {
    expect(gridRect.width, lessThan(breakpoint));
  } else if (expectedDelta == 0) {
    expect(gridRect.width, closeTo(breakpoint, _boundaryTolerance));
  } else {
    expect(gridRect.width, greaterThan(breakpoint));
  }

  final rectangles = List<Rect>.generate(
    itemCount,
    (index) => tester.getRect(itemFinder.at(index)),
  );

  final actualColumns = _countColumns(rectangles);
  final rows = _groupRows(rectangles);

  expect(
    actualColumns,
    scenario.columns,
    reason: 'Perubahan jumlah kolom tidak sesuai breakpoint.',
  );

  expect(
    rows.length,
    scenario.rows,
    reason: 'Jumlah baris breakpoint tidak sesuai.',
  );

  _verifyItemBounds(
    rectangles: rectangles,
    gridRect: gridRect,
    expectedItemWidth: scenario.itemWidth,
    itemName: itemName,
    tolerance: _boundaryTolerance,
  );

  _verifyRows(
    rows: rows,
    gridRect: gridRect,
    expectedColumns: scenario.columns,
    expectedItemCount: itemCount,
    expectedItemWidth: scenario.itemWidth,
    itemName: itemName,
    tolerance: _boundaryTolerance,
  );

  _verifyFullRowWidths(
    rows: rows,
    gridRect: gridRect,
    expectedColumns: scenario.columns,
    expectedContentWidth: scenario.contentWidth,
    itemName: itemName,
  );

  _verifyVisualOrder(
    rectangles: rectangles,
    rows: rows,
    expectedItemCount: itemCount,
    itemName: itemName,
  );

  expectNoResponsiveException(
    tester,
    reason: '$itemName breakpoint mengalami layout exception.',
  );

  final overlapChecks = itemCount * (itemCount - 1) ~/ 2;

  debugPrint(
    '[BOUNDARY SCENARIO] '
    '${scenario.id} | '
    '${scenario.name} | '
    'Viewport: ${scenario.size.width.toInt()} dp',
  );

  debugPrint(
    '[BOUNDARY CONTENT] '
    'Expected: ${scenario.contentWidth.toStringAsFixed(2)} dp | '
    'Actual: ${gridRect.width.toStringAsFixed(2)} dp | '
    'Threshold: $breakpoint dp',
  );

  debugPrint(
    '[BOUNDARY DELTA] '
    'Expected: ${expectedDelta.toStringAsFixed(2)} dp | '
    'Actual: ${boundaryDelta.toStringAsFixed(2)} dp',
  );

  debugPrint(
    '[BOUNDARY GEOMETRY] '
    'Columns: $actualColumns | '
    'Rows: ${rows.length} | '
    'Item width: ${rectangles.first.width.toStringAsFixed(2)} dp',
  );

  debugPrint(
    '[BOUNDARY COVERAGE] '
    'Items: $itemCount | '
    'Pairwise overlap checks: $overlapChecks | '
    'Full row width checks: ${rows.length}',
  );

  debugPrint(
    '[BOUNDARY VALIDATION] '
    'Geometry precision: PASS | '
    'Visual order: PASS | '
    'Spacing: PASS | '
    'Overlap: NONE',
  );
}

// Memverifikasi breakpoint BentoCard
Future<void> _verifyBentoBreakpoint(
  WidgetTester tester,
  _GridBoundaryScenario scenario,
) async {
  await _verifyBentoGrid(
    tester,
    viewportSize: scenario.size,
    expectedColumns: scenario.columns,
  );

  final gridFinder = _findBentoGrid();

  _verifyBoundaryGeometry(
    tester: tester,
    gridFinder: gridFinder,
    itemFinder: _findBentoItems(gridFinder),
    scenario: scenario,
    itemCount: _bentoItemCount,
    breakpoint: _bentoBreakpoint,
    itemName: 'BentoCard',
  );
}

// Memverifikasi breakpoint color palette
Future<void> _verifyPaletteBreakpoint(
  WidgetTester tester,
  _GridBoundaryScenario scenario,
) async {
  await _verifyPaletteGrid(
    tester,
    viewportSize: scenario.size,
    expectedColumns: scenario.columns,
  );

  final gridFinder = _findPaletteGrid();

  _verifyBoundaryGeometry(
    tester: tester,
    gridFinder: gridFinder,
    itemFinder: _findPaletteItems(gridFinder),
    scenario: scenario,
    itemCount: _paletteItemCount,
    breakpoint: _paletteBreakpoint,
    itemName: 'Color swatch',
  );
}

// Memastikan konten internal berada dalam batas kartu
void _verifyFullWidthCardContent({
  required WidgetTester tester,
  required Finder cardFinder,
  required Rect cardRect,
  required String title,
  required String value,
  required String subtitle,
}) {
  final contents = [title, value, subtitle];

  final rectangles = <Rect>[];

  for (final content in contents) {
    final contentFinder = find.descendant(
      of: cardFinder,
      matching: find.text(content),
    );

    expect(
      contentFinder,
      findsOneWidget,
      reason: 'Konten "$content" harus tersedia dalam kartu.',
    );

    final rect = tester.getRect(contentFinder);

    expect(rect.isFinite, isTrue);

    expect(rect.width, greaterThan(0));

    expect(rect.height, greaterThan(0));

    expect(rect.left, greaterThanOrEqualTo(cardRect.left - _boundaryTolerance));

    expect(rect.right, lessThanOrEqualTo(cardRect.right + _boundaryTolerance));

    expect(rect.top, greaterThanOrEqualTo(cardRect.top - _boundaryTolerance));

    expect(
      rect.bottom,
      lessThanOrEqualTo(cardRect.bottom + _boundaryTolerance),
    );

    rectangles.add(rect);

    debugPrint(
      '[FULL WIDTH CONTENT] '
      '$content | '
      'Width: ${rect.width.toStringAsFixed(2)} dp | '
      'Height: ${rect.height.toStringAsFixed(2)} dp | '
      'Bounds: PASS',
    );
  }

  // Memastikan urutan konten dari atas ke bawah
  expect(
    rectangles[0].bottom,
    lessThanOrEqualTo(rectangles[1].top + _boundaryTolerance),
  );

  expect(
    rectangles[1].bottom,
    lessThanOrEqualTo(rectangles[2].top + _boundaryTolerance),
  );

  _verifyNoOverlap(rectangles, itemName: 'Full width card content');
}

// Memverifikasi properti dan geometry kartu full width
Rect _verifyFullWidthCard({
  required WidgetTester tester,
  required Finder cardFinder,
  required Size viewportSize,
  required double expectedWidth,
  required String title,
  required String value,
  required String subtitle,
  required BentoCardVariant variant,
}) {
  expect(cardFinder, findsOneWidget);

  final card = tester.widget<BentoCard>(cardFinder);
  final cardRect = tester.getRect(cardFinder);

  // Memastikan identitas dan interaktivitas kartu
  expect(card.title, title);
  expect(card.value, value);
  expect(card.subtitle, subtitle);
  expect(card.variant, variant);
  expect(card.onTap, isNotNull);

  // Memastikan ukuran kartu valid
  expect(cardRect.isFinite, isTrue);

  expect(cardRect.width, greaterThan(0));

  expect(cardRect.height, greaterThan(0));

  expect(
    cardRect.width,
    closeTo(expectedWidth, _boundaryTolerance),
    reason: '$title harus menggunakan seluruh content width.',
  );

  // Memastikan alignment dan page padding
  expect(cardRect.left, closeTo(_expectedPagePadding, _boundaryTolerance));

  expect(
    cardRect.right,
    closeTo(viewportSize.width - _expectedPagePadding, _boundaryTolerance),
  );

  expect(
    viewportSize.width - cardRect.right,
    closeTo(_expectedPagePadding, _boundaryTolerance),
  );

  // Memastikan kartu berada di luar Wrap grid
  final wrapAncestor = find.ancestor(
    of: cardFinder,
    matching: find.byType(Wrap),
  );

  expect(
    wrapAncestor,
    findsNothing,
    reason: '$title tidak boleh menjadi bagian Wrap grid.',
  );

  _verifyFullWidthCardContent(
    tester: tester,
    cardFinder: cardFinder,
    cardRect: cardRect,
    title: title,
    value: value,
    subtitle: subtitle,
  );

  debugPrint(
    '[FULL WIDTH CARD] '
    '$title | '
    'Expected: ${expectedWidth.toStringAsFixed(2)} dp | '
    'Actual: ${cardRect.width.toStringAsFixed(2)} dp | '
    'Height: ${cardRect.height.toStringAsFixed(2)} dp',
  );

  debugPrint(
    '[FULL WIDTH ALIGNMENT] '
    'Left: ${cardRect.left.toStringAsFixed(2)} dp | '
    'Right padding: '
    '${(viewportSize.width - cardRect.right).toStringAsFixed(2)} dp | '
    'Precision: PASS',
  );

  debugPrint(
    '[FULL WIDTH PROPERTIES] '
    'Title: PASS | '
    'Value: PASS | '
    'Subtitle: PASS | '
    'Variant: PASS | '
    'Interactive: PASS | '
    'Outside Wrap: PASS',
  );

  return cardRect;
}

// Memverifikasi kedua kartu full width terhadap grid
Future<void> _verifyFullWidthBentoCards(
  WidgetTester tester, {
  required Size viewportSize,
}) async {
  _verifyGeometryTokens();

  final expectedWidth = _fullWidthExpectedWidths[viewportSize.width];

  if (expectedWidth == null) {
    throw StateError('Expected width viewport belum tersedia.');
  }

  final balanceFinder = _findBentoCard(
    'Pendapatan Bersih',
    BentoCardVariant.balance,
  );

  final vehicleFinder = _findBentoCard(
    'Kendaraan Utama',
    BentoCardVariant.neutral,
  );

  // Membawa bagian BentoCard ke area pengujian
  await scrollToResponsiveWidget(tester, balanceFinder);

  expect(balanceFinder, findsOneWidget);

  expect(vehicleFinder, findsOneWidget);

  final gridFinder = _findBentoGrid();

  expect(gridFinder, findsOneWidget);

  final gridItems = _findBentoItems(gridFinder);

  expect(gridItems, findsNWidgets(_bentoItemCount));

  _verifySharedBentoAncestor(gridFinder);

  // Memastikan kedua kartu bukan bagian grid
  expect(
    find.descendant(of: gridFinder, matching: balanceFinder),
    findsNothing,
  );

  expect(
    find.descendant(of: gridFinder, matching: vehicleFinder),
    findsNothing,
  );

  // Memverifikasi Balance Card
  final balanceRect = _verifyFullWidthCard(
    tester: tester,
    cardFinder: balanceFinder,
    viewportSize: viewportSize,
    expectedWidth: expectedWidth,
    title: 'Pendapatan Bersih',
    value: 'Rp130.000',
    subtitle: 'Hari ini',
    variant: BentoCardVariant.balance,
  );

  // Memverifikasi Vehicle Card
  final vehicleRect = _verifyFullWidthCard(
    tester: tester,
    cardFinder: vehicleFinder,
    viewportSize: viewportSize,
    expectedWidth: expectedWidth,
    title: 'Kendaraan Utama',
    value: 'Honda Beat',
    subtitle: 'Motor operasional',
    variant: BentoCardVariant.neutral,
  );

  final gridRect = tester.getRect(gridFinder);

  _verifyGridBounds(
    gridRect: gridRect,
    viewportSize: viewportSize,
    itemName: 'BentoCard',
    tolerance: _boundaryTolerance,
  );

  expect(gridRect.width, closeTo(expectedWidth, _boundaryTolerance));

  // Memastikan kedua kartu sejajar dengan grid
  for (final rect in [balanceRect, vehicleRect]) {
    expect(rect.left, closeTo(gridRect.left, _boundaryTolerance));

    expect(rect.right, closeTo(gridRect.right, _boundaryTolerance));

    expect(rect.width, closeTo(gridRect.width, _boundaryTolerance));
  }

  // Memastikan urutan vertikal kartu dan grid
  expect(balanceRect.bottom, lessThanOrEqualTo(gridRect.top));

  expect(gridRect.bottom, lessThanOrEqualTo(vehicleRect.top));

  final balanceToGrid = gridRect.top - balanceRect.bottom;

  final gridToVehicle = vehicleRect.top - gridRect.bottom;

  // Memastikan spacing antarbagian
  expect(
    balanceToGrid,
    closeTo(_expectedGridSpacing, _boundaryTolerance),
    reason: 'Spacing antara Balance Card dan grid tidak sesuai.',
  );

  expect(
    gridToVehicle,
    closeTo(_expectedGridSpacing, _boundaryTolerance),
    reason: 'Spacing antara grid dan Vehicle Card tidak sesuai.',
  );

  _verifyNoOverlap([
    balanceRect,
    gridRect,
    vehicleRect,
  ], itemName: 'BentoCard layout');

  expectNoResponsiveException(
    tester,
    reason: 'Full width BentoCard mengalami layout exception.',
  );

  debugPrint(
    '[FULL WIDTH VIEWPORT] '
    '${viewportSize.width.toInt()} dp | '
    'Content: ${expectedWidth.toStringAsFixed(2)} dp',
  );

  debugPrint(
    '[FULL WIDTH ORDER] '
    'Balance Card -> Grid -> Vehicle Card | PASS',
  );

  debugPrint(
    '[FULL WIDTH SPACING] '
    'Balance to grid: '
    '${balanceToGrid.toStringAsFixed(2)} dp | '
    'Grid to vehicle: '
    '${gridToVehicle.toStringAsFixed(2)} dp',
  );

  debugPrint(
    '[FULL WIDTH COVERAGE] '
    'Cards: 2 | '
    'Content elements: 6 | '
    'Content overlap checks: 6 | '
    'Layout overlap checks: 3 | '
    'Grid alignment: PASS | '
    'Content bounds: PASS | '
    'Visual order: PASS | '
    'Overlap: NONE',
  );
}

void main() {
  group('RSP-03 Grid & BentoCard Adaptation', () {
    // RGD-01: Menguji color palette pada lima viewport
    for (final viewport in responsiveViewports) {
      for (final themeMode in responsiveThemeModes) {
        final themeName = responsiveThemeName(themeMode);

        testWidgets('RGD-01 Color Palette Grid - '
            '${viewport.description} - $themeName', (tester) async {
          try {
            await pumpResponsiveDesignSystem(
              tester,
              size: viewport.size,
              themeMode: themeMode,
            );

            expectResponsiveViewport(tester, viewport.size);

            expectResponsiveTheme(tester, themeMode);

            final contentWidth = viewport.width - AppSpacing.pagePadding * 2;

            final expectedColumns = contentWidth >= _paletteBreakpoint ? 4 : 2;

            await _verifyPaletteGrid(
              tester,
              viewportSize: viewport.size,
              expectedColumns: expectedColumns,
            );

            debugPrint(
              '[PASS] RGD-01 | '
              '${viewport.description} - $themeName | '
              '$expectedColumns columns | '
              '$_paletteItemCount swatches | '
              'No layout exception',
            );
          } finally {
            await disposeResponsiveWidget(tester);
          }
        });
      }
    }

    // RGD-02: Menguji BentoCard pada lima viewport
    for (final viewport in responsiveViewports) {
      for (final themeMode in responsiveThemeModes) {
        final themeName = responsiveThemeName(themeMode);

        testWidgets('RGD-02 BentoCard Grid - '
            '${viewport.description} - $themeName', (tester) async {
          try {
            await pumpResponsiveDesignSystem(
              tester,
              size: viewport.size,
              themeMode: themeMode,
            );

            expectResponsiveViewport(tester, viewport.size);

            expectResponsiveTheme(tester, themeMode);

            final contentWidth = viewport.width - AppSpacing.pagePadding * 2;

            final expectedColumns = contentWidth >= _bentoBreakpoint ? 2 : 1;

            await _verifyBentoGrid(
              tester,
              viewportSize: viewport.size,
              expectedColumns: expectedColumns,
            );

            debugPrint(
              '[PASS] RGD-02 | '
              '${viewport.description} - $themeName | '
              '$expectedColumns columns | '
              '$_bentoItemCount cards | '
              'No layout exception',
            );
          } finally {
            await disposeResponsiveWidget(tester);
          }
        });
      }
    }

    // RGD-03: Menguji batas perubahan kolom BentoCard
    for (final scenario in _bentoBoundaryCases) {
      for (final themeMode in responsiveThemeModes) {
        final themeName = responsiveThemeName(themeMode);

        testWidgets('RGD-03 BentoCard Breakpoint - '
            '${scenario.description} - $themeName', (tester) async {
          try {
            await pumpResponsiveDesignSystem(
              tester,
              size: scenario.size,
              themeMode: themeMode,
            );

            expectResponsiveViewport(tester, scenario.size);

            expectResponsiveTheme(tester, themeMode);

            await _verifyBentoBreakpoint(tester, scenario);

            debugPrint(
              '[PASS] RGD-03 | '
              '${scenario.description} - $themeName | '
              '${scenario.columns} columns | '
              'Boundary verified | '
              'No layout exception',
            );
          } finally {
            await disposeResponsiveWidget(tester);
          }
        });
      }
    }

    // RGD-04: Menguji batas perubahan kolom color palette
    for (final scenario in _paletteBoundaryCases) {
      for (final themeMode in responsiveThemeModes) {
        final themeName = responsiveThemeName(themeMode);

        testWidgets('RGD-04 Color Palette Breakpoint - '
            '${scenario.description} - $themeName', (tester) async {
          try {
            await pumpResponsiveDesignSystem(
              tester,
              size: scenario.size,
              themeMode: themeMode,
            );

            expectResponsiveViewport(tester, scenario.size);

            expectResponsiveTheme(tester, themeMode);

            await _verifyPaletteBreakpoint(tester, scenario);

            debugPrint(
              '[PASS] RGD-04 | '
              '${scenario.description} - $themeName | '
              '${scenario.columns} columns | '
              '$_paletteItemCount swatches | '
              'Boundary verified | '
              'No layout exception',
            );
          } finally {
            await disposeResponsiveWidget(tester);
          }
        });
      }
    }

    // RGD-05: Menguji kartu full width pada lima viewport
    for (final viewport in responsiveViewports) {
      for (final themeMode in responsiveThemeModes) {
        final themeName = responsiveThemeName(themeMode);

        testWidgets('RGD-05 Full Width BentoCard - '
            '${viewport.description} - $themeName', (tester) async {
          try {
            await pumpResponsiveDesignSystem(
              tester,
              size: viewport.size,
              themeMode: themeMode,
            );

            expectResponsiveViewport(tester, viewport.size);

            expectResponsiveTheme(tester, themeMode);

            await _verifyFullWidthBentoCards(
              tester,
              viewportSize: viewport.size,
            );

            debugPrint(
              '[PASS] RGD-05 | '
              '${viewport.description} - $themeName | '
              '2 full width cards | '
              'Content bounds verified | '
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
