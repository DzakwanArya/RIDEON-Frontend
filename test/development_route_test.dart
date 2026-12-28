import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:rideon/core/routes/app_router.dart';
import 'package:rideon/core/routes/app_routes.dart';
import 'package:rideon/core/theme/app_theme.dart';
import 'package:rideon/core/theme/theme_provider.dart';
import 'package:rideon/dev/design_system/pages/design_system_page.dart';

void main() {
  group('Development Tools Access', () {
    // Mengizinkan akses pada debug development
    test('Development debug mengizinkan akses', () {
      expect(
        AppRouter.canEnableDevelopmentTools(isDebug: true, isDevelopment: true),
        isTrue,
      );
    });

    // Menolak akses staging dan production
    test('Non-development debug menolak akses', () {
      expect(
        AppRouter.canEnableDevelopmentTools(
          isDebug: true,
          isDevelopment: false,
        ),
        isFalse,
      );
    });

    // Menolak akses development pada non-debug build
    test('Development non-debug menolak akses', () {
      expect(
        AppRouter.canEnableDevelopmentTools(
          isDebug: false,
          isDevelopment: true,
        ),
        isFalse,
      );
    });

    // Menolak akses non-development dan non-debug
    test('Non-development non-debug menolak akses', () {
      expect(
        AppRouter.canEnableDevelopmentTools(
          isDebug: false,
          isDevelopment: false,
        ),
        isFalse,
      );
    });
  });

  group('Design System Navigation', () {
    // Menguji registrasi route development
    test('Design System route berhasil terdaftar', () {
      final router = AppRouter.createRouter();
      addTearDown(router.dispose);

      expect(AppRouter.enableDevelopmentTools, isTrue);

      expect(
        router.namedLocation(AppRoutes.designSystemName),
        AppRoutes.designSystem,
      );
    });

    // Menguji navigasi dari Dashboard menuju preview
    testWidgets('Membuka Design System Preview dari Dashboard', (tester) async {
      final router = AppRouter.createRouter();
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(),
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Mencari menu development pada Dashboard
      final previewMenu = find.text('Design System Preview');

      await tester.scrollUntilVisible(
        previewMenu,
        300,
        scrollable: find.byType(Scrollable).first,
      );

      expect(previewMenu, findsOneWidget);

      // Membuka halaman preview
      await tester.tap(previewMenu);

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(DesignSystemPage), findsOneWidget);

      expect(find.text('Brand Identity'), findsOneWidget);

      expect(tester.takeException(), isNull);

      // Kembali menuju Dashboard
      router.pop();

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(DesignSystemPage), findsNothing);

      expect(tester.takeException(), isNull);
    });
  });
}
