import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rideon/shared/widgets/app_card.dart';
import 'package:rideon/shared/widgets/bento_card.dart';

import 'design_system_test_helper.dart';

// Standar minimum area sentuh Android.
const double _minimumTouchTarget = 48.0;

// Jarak titik sentuhan dari batas card.
const double _edgeInset = 4.0;

// Menyimpan data skenario pengujian card.
class _CardScenario {
  final String name;
  final String detailText;
  final bool isAppCard;

  const _CardScenario({
    required this.name,
    required this.detailText,
    this.isAppCard = false,
  });
}

// Daftar interactive card sesuai source Design System.
const List<_CardScenario> _scenarios = [
  _CardScenario(name: 'Honda Beat', detailText: 'Honda Beat', isAppCard: true),
  _CardScenario(name: 'Pendapatan Bersih', detailText: 'Rp130.000'),
  _CardScenario(name: 'Pendapatan', detailText: 'Rp150.000'),
  _CardScenario(name: 'Pengeluaran', detailText: 'Rp35.000'),
  _CardScenario(name: 'Tip Customer', detailText: 'Rp15.000'),
  _CardScenario(name: 'Service Motor', detailText: '7 Hari'),
];

// Mencari card tanpa mengambil elemen sebelum tersedia.
Finder _findCard(_CardScenario scenario) {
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

// Mencari InkWell aktif pada card.
Finder _findCardTouchTarget(Finder card) {
  return find.descendant(
    of: card,
    matching: find.byWidgetPredicate(
      (widget) => widget is InkWell && widget.onTap != null,
    ),
  );
}

// Menampilkan card dan memastikan finder valid.
Future<void> _scrollToCard(WidgetTester tester, _CardScenario scenario) async {
  // Menggunakan teks sebagai target scroll awal AppCard.
  if (scenario.isAppCard) {
    await scrollToPreview(tester, find.text('Lihat detail kendaraan'));
  }

  final Finder card = _findCard(scenario);

  await scrollToPreview(tester, card);

  expect(
    card,
    findsOneWidget,
    reason: '${scenario.name} harus ditemukan tepat satu kali.',
  );
}

// Mengukur area sentuh aktual.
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

// Menentukan lima titik sentuhan.
Map<String, Offset> _getTouchPoints(Rect rect) {
  return {
    'Tengah': rect.center,
    'Atas': Offset(rect.center.dx, rect.top + _edgeInset),
    'Bawah': Offset(rect.center.dx, rect.bottom - _edgeInset),
    'Kiri': Offset(rect.left + _edgeInset, rect.center.dy),
    'Kanan': Offset(rect.right - _edgeInset, rect.center.dy),
  };
}

// Menutup modal dan menyelesaikan animasinya.
Future<void> _closeCardDetail(WidgetTester tester) async {
  final Finder sheet = find.byType(BottomSheet);

  expect(sheet, findsOneWidget);

  final Finder closeButton = find.descendant(
    of: sheet,
    matching: find.text('Tutup'),
  );

  expect(closeButton, findsOneWidget);

  await tester.ensureVisible(closeButton);
  await tester.pump();

  await tester.tap(closeButton);

  await finishPreviewAnimation(tester);

  expect(sheet, findsNothing);
}

void main() {
  group('TTV-04 Interactive Card Touch Target', () {
    for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
      final String themeName = themeMode == ThemeMode.light
          ? 'Light Mode'
          : 'Dark Mode';

      for (final scenario in _scenarios) {
        // Mengukur area sentuh setiap interactive card.
        testWidgets('${scenario.name} memenuhi 48 dp - $themeName', (
          tester,
        ) async {
          await pumpDesignSystemPage(tester, themeMode: themeMode);

          await _scrollToCard(tester, scenario);

          final Finder card = _findCard(scenario);

          final Finder touchTarget = _findCardTouchTarget(card);

          _expectMinimumTouchTarget(
            tester,
            touchTarget,
            componentName: '${scenario.name} - $themeName',
          );

          await disposePreview(tester);
        });

        // Menguji lima titik dan modal detail aktual.
        testWidgets('${scenario.name} menerima lima titik sentuhan '
            '- $themeName', (tester) async {
          await pumpDesignSystemPage(tester, themeMode: themeMode);

          await _scrollToCard(tester, scenario);

          final Finder card = _findCard(scenario);

          final Finder touchTarget = _findCardTouchTarget(card);

          expect(touchTarget, findsOneWidget);

          final Rect initialRect = tester.getRect(touchTarget);

          final List<String> pointNames = _getTouchPoints(initialRect).keys
              .toList();

          for (final pointName in pointNames) {
            // Memastikan card terlihat setelah modal ditutup.
            await _scrollToCard(tester, scenario);

            final Rect currentRect = tester.getRect(touchTarget);

            final Offset point = _getTouchPoints(currentRect)[pointName]!;

            expect(find.byType(BottomSheet), findsNothing);

            // Menekan koordinat pada area InkWell.
            await tester.tapAt(point);

            await finishPreviewAnimation(tester);

            final Finder sheet = find.byType(BottomSheet);

            expect(
              sheet,
              findsOneWidget,
              reason:
                  '${scenario.name} gagal membuka modal '
                  'pada titik $pointName.',
            );

            // Memastikan detail berasal dari card yang benar.
            expect(
              find.descendant(
                of: sheet,
                matching: find.textContaining(scenario.detailText),
              ),
              findsWidgets,
            );

            await _closeCardDetail(tester);

            debugPrint(
              '$themeName - ${scenario.name} '
              '$pointName: PASS',
            );
          }

          await disposePreview(tester);
        });
      }

      // Memastikan AppCard tanpa callback tidak interaktif.
      testWidgets('Noninteractive AppCard tidak memicu aksi '
          '- $themeName', (tester) async {
        await pumpPreviewWidget(
          tester,
          const AppCard(child: Text('Static AppCard')),
          themeMode: themeMode,
        );

        final Finder card = find.byType(AppCard);

        expect(card, findsOneWidget);

        expect(_findCardTouchTarget(card), findsNothing);

        await tester.tapAt(tester.getCenter(card));

        await finishPreviewAnimation(tester);

        expect(find.byType(BottomSheet), findsNothing);

        expect(find.text('Static AppCard'), findsOneWidget);

        expect(tester.takeException(), isNull);

        debugPrint('$themeName - Noninteractive AppCard: PASS');

        await disposePreview(tester);
      });

      // Memastikan BentoCard tanpa callback tidak interaktif.
      testWidgets('Noninteractive BentoCard tidak memicu aksi '
          '- $themeName', (tester) async {
        await pumpPreviewWidget(
          tester,
          const BentoCard(
            title: 'Kendaraan',
            value: 'Honda Beat',
            icon: Icons.two_wheeler,
            variant: BentoCardVariant.neutral,
          ),
          themeMode: themeMode,
        );

        final Finder card = find.byType(BentoCard);

        expect(card, findsOneWidget);

        expect(_findCardTouchTarget(card), findsNothing);

        await tester.tapAt(tester.getCenter(card));

        await finishPreviewAnimation(tester);

        expect(find.byType(BottomSheet), findsNothing);

        expect(find.text('Honda Beat'), findsOneWidget);

        expect(tester.takeException(), isNull);

        debugPrint('$themeName - Noninteractive BentoCard: PASS');

        await disposePreview(tester);
      });

      // Memastikan callback AppCard dipanggil satu kali per tap.
      testWidgets('AppCard callback dipanggil tepat satu kali per tap '
          '- $themeName', (tester) async {
        int tapCount = 0;

        await pumpPreviewWidget(
          tester,
          AppCard(
            onTap: () => tapCount++,
            child: const SizedBox(
              width: 240,
              height: 80,
              child: Center(child: Text('Interactive AppCard')),
            ),
          ),
          themeMode: themeMode,
        );

        final Finder target = _findCardTouchTarget(find.byType(AppCard));

        expect(target, findsOneWidget);

        final points = _getTouchPoints(tester.getRect(target));

        for (final entry in points.entries) {
          final int previousCount = tapCount;

          await tester.tapAt(entry.value);
          await tester.pump();

          expect(tapCount, previousCount + 1);
        }

        expect(tapCount, 5);

        debugPrint('$themeName - AppCard callback: 5/5 PASS');

        await disposePreview(tester);
      });

      // Memastikan callback BentoCard dipanggil satu kali per tap.
      testWidgets('BentoCard callback dipanggil tepat satu kali per tap '
          '- $themeName', (tester) async {
        int tapCount = 0;

        await pumpPreviewWidget(
          tester,
          BentoCard(
            title: 'Pendapatan',
            value: 'Rp150.000',
            icon: Icons.trending_up,
            variant: BentoCardVariant.income,
            onTap: () => tapCount++,
          ),
          themeMode: themeMode,
        );

        final Finder target = _findCardTouchTarget(find.byType(BentoCard));

        expect(target, findsOneWidget);

        final points = _getTouchPoints(tester.getRect(target));

        for (final entry in points.entries) {
          final int previousCount = tapCount;

          await tester.tapAt(entry.value);
          await tester.pump();

          expect(tapCount, previousCount + 1);
        }

        expect(tapCount, 5);

        debugPrint('$themeName - BentoCard callback: 5/5 PASS');

        await disposePreview(tester);
      });
    }
  });
}
