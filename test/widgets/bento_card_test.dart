import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rideon/shared/widgets/bento_card.dart';

import 'test_helper.dart';

void main() {
  group('BentoCard', () {
    // Menguji informasi utama kartu
    testWidgets('Menampilkan title, value dan subtitle', (tester) async {
      await pumpTestWidget(
        tester,
        const BentoCard(
          title: 'Pendapatan Bersih',
          value: 'Rp130.000',
          subtitle: 'Hari ini',
          icon: Icons.wallet_outlined,
          variant: BentoCardVariant.balance,
        ),
      );

      expect(find.text('Pendapatan Bersih'), findsOneWidget);
      expect(find.text('Rp130.000'), findsOneWidget);
      expect(find.text('Hari ini'), findsOneWidget);
    });

    // Menguji tampilan nominal negatif
    testWidgets('Mendukung nominal negatif', (tester) async {
      await pumpTestWidget(
        tester,
        const BentoCard(
          title: 'Pendapatan Bersih',
          value: '-Rp35.000',
          icon: Icons.wallet_outlined,
          variant: BentoCardVariant.balance,
        ),
      );

      expect(find.text('-Rp35.000'), findsOneWidget);
    });

    // Menguji interaksi dan indikator navigasi
    testWidgets('Menjalankan callback dan menampilkan arrow', (tester) async {
      int tapCount = 0;

      await pumpTestWidget(
        tester,
        BentoCard(
          title: 'Pendapatan',
          value: 'Rp150.000',
          icon: Icons.trending_up,
          onTap: () => tapCount++,
        ),
      );

      expect(find.byIcon(Icons.arrow_outward_rounded), findsOneWidget);

      await tester.tap(find.text('Rp150.000'));
      await tester.pump();

      expect(tapCount, 1);
    });

    // Menguji seluruh variant pada light dan dark mode
    testWidgets('Seluruh variant mendukung kedua tema', (tester) async {
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        for (final variant in BentoCardVariant.values) {
          await pumpTestWidget(
            tester,
            BentoCard(
              title: variant.name,
              value: 'Rp100.000',
              icon: Icons.wallet_outlined,
              variant: variant,
            ),
            themeMode: mode,
          );

          await tester.pumpAndSettle();

          expect(find.text(variant.name), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      }
    });

    // Menguji layout dua kartu pada lebar layar kecil
    testWidgets('Bento grid tidak mengalami overflow', (tester) async {
      await pumpTestWidget(
        tester,
        const SizedBox(
          width: 320,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: BentoCard(
                  title: 'Pendapatan',
                  value: 'Rp150.000',
                  icon: Icons.trending_up,
                  variant: BentoCardVariant.income,
                  valueFontSize: 18,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: BentoCard(
                  title: 'Pengeluaran',
                  value: 'Rp35.000',
                  icon: Icons.trending_down,
                  variant: BentoCardVariant.expense,
                  valueFontSize: 18,
                ),
              ),
            ],
          ),
        ),
      );

      expect(find.byType(BentoCard), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });
  });
}
