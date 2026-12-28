import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rideon/shared/widgets/bento_card.dart';

import 'design_system_test_helper.dart';

// Mencari BentoCard berdasarkan judul
Finder findBentoCard(String title) {
  return find.byWidgetPredicate(
    (widget) => widget is BentoCard && widget.title == title,
  );
}

// Memastikan modal detail tampil
Future<void> verifyDetailSheet(
  WidgetTester tester, {
  required Finder card,
  required String detailTitle,
  required String detailValue,
}) async {
  await tapPreview(tester, card);

  await finishPreviewAnimation(tester);

  final bottomSheet = find.byType(BottomSheet);

  expect(bottomSheet, findsOneWidget);

  expect(
    find.descendant(of: bottomSheet, matching: find.text(detailTitle)),
    findsWidgets,
  );

  expect(
    find.descendant(of: bottomSheet, matching: find.text(detailValue)),
    findsWidgets,
  );

  // Menutup modal detail
  Navigator.of(tester.element(bottomSheet)).pop();

  await finishPreviewAnimation(tester);

  expect(bottomSheet, findsNothing);
  expect(tester.takeException(), isNull);
}

void main() {
  group('Interactive AppCard & BentoCard', () {
    // Menguji detail kendaraan
    testWidgets('CARD-01: membuka detail kendaraan', (tester) async {
      await pumpDesignSystemPage(tester);

      await verifyDetailSheet(
        tester,
        card: find.text('Lihat detail kendaraan'),
        detailTitle: 'Detail Kendaraan',
        detailValue: 'Honda Beat',
      );

      await disposePreview(tester);
    });

    // Menguji detail pendapatan bersih
    testWidgets('CARD-02: membuka detail pendapatan bersih', (tester) async {
      await pumpDesignSystemPage(tester);

      await verifyDetailSheet(
        tester,
        card: findBentoCard('Pendapatan Bersih'),
        detailTitle: 'Pendapatan Bersih',
        detailValue: 'Rp130.000',
      );

      await disposePreview(tester);
    });

    // Menguji detail pendapatan order
    testWidgets('CARD-03: membuka detail pendapatan', (tester) async {
      await pumpDesignSystemPage(tester);

      await verifyDetailSheet(
        tester,
        card: findBentoCard('Pendapatan'),
        detailTitle: 'Detail Pendapatan',
        detailValue: 'Rp150.000',
      );

      await disposePreview(tester);
    });

    // Menguji detail pengeluaran
    testWidgets('CARD-04: membuka detail pengeluaran', (tester) async {
      await pumpDesignSystemPage(tester);

      await verifyDetailSheet(
        tester,
        card: findBentoCard('Pengeluaran'),
        detailTitle: 'Detail Pengeluaran',
        detailValue: 'Rp35.000',
      );

      await disposePreview(tester);
    });

    // Menguji detail tip customer
    testWidgets('CARD-05: membuka detail tip customer', (tester) async {
      await pumpDesignSystemPage(tester);

      await verifyDetailSheet(
        tester,
        card: findBentoCard('Tip Customer'),
        detailTitle: 'Detail Tip Customer',
        detailValue: 'Rp15.000',
      );

      await disposePreview(tester);
    });

    // Menguji detail jadwal service berbasis tanggal
    testWidgets('CARD-06: membuka detail service motor', (tester) async {
      await pumpDesignSystemPage(tester);

      await verifyDetailSheet(
        tester,
        card: findBentoCard('Service Motor'),
        detailTitle: 'Service Reminder',
        detailValue: '30 Desember 2026',
      );

      await disposePreview(tester);
    });
  });
}
