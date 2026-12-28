import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rideon/core/theme/app_colors.dart';
import 'package:rideon/shared/widgets/app_card.dart';

import 'test_helper.dart';

void main() {
  group('AppCard', () {
    // Menguji tampilan konten kartu
    testWidgets('Menampilkan child widget', (tester) async {
      await pumpTestWidget(
        tester,
        const AppCard(child: Text('Informasi RIDEON')),
      );

      expect(find.text('Informasi RIDEON'), findsOneWidget);
    });

    // Menguji interaksi kartu
    testWidgets('Menjalankan callback onTap', (tester) async {
      int tapCount = 0;

      await pumpTestWidget(
        tester,
        AppCard(onTap: () => tapCount++, child: const Text('Buka Detail')),
      );

      await tester.tap(find.text('Buka Detail'));
      await tester.pump();

      expect(tapCount, 1);
    });

    // Menguji ukuran kartu
    testWidgets('Mendukung custom width dan height', (tester) async {
      await pumpTestWidget(
        tester,
        const AppCard(width: 250, height: 120, child: Text('Custom Card')),
      );

      final size = tester.getSize(find.byType(AppCard));

      expect(size.width, 250);
      expect(size.height, 120);
    });

    // Menguji warna kartu pada kedua tema
    testWidgets('Menyesuaikan background dengan tema', (tester) async {
      const card = AppCard(child: Text('Theme Card'));

      final materialFinder = find.descendant(
        of: find.byType(AppCard),
        matching: find.byType(Material),
      );

      await pumpTestWidget(tester, card);

      expect(
        tester.widget<Material>(materialFinder).color,
        AppColors.lightSurface,
      );

      await pumpTestWidget(tester, card, themeMode: ThemeMode.dark);

      await tester.pumpAndSettle();

      expect(
        tester.widget<Material>(materialFinder).color,
        AppColors.darkSurface,
      );
    });
  });
}
