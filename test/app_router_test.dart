import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rideon/core/routes/app_router.dart';
import 'package:rideon/core/routes/app_routes.dart';
import 'package:rideon/core/theme/theme_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  // Menguji route awal dashboard
  testWidgets('Opens dashboard route', (tester) async {
    final router = AppRouter.createRouter();

    addTearDown(router.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ThemeProvider(),
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Routing & Navigation Ready'), findsOneWidget);
  });

  // Menguji navigasi menuju halaman income
  testWidgets('Navigates to income page', (tester) async {
    final router = AppRouter.createRouter();

    addTearDown(router.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ThemeProvider(),
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await tester.pumpAndSettle();

    router.goNamed(AppRoutes.incomeName);

    await tester.pumpAndSettle();

    expect(find.text('Income Tracker'), findsWidgets);
    expect(find.text('Halaman sedang dalam pengembangan'), findsOneWidget);
  });

  // Menguji navigasi kembali ke dashboard
  testWidgets('Returns to dashboard', (tester) async {
    final router = AppRouter.createRouter(initialLocation: AppRoutes.expense);

    addTearDown(router.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ThemeProvider(),
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('Kembali ke Dashboard'));

    await tester.pumpAndSettle();

    expect(find.text('Routing & Navigation Ready'), findsOneWidget);
  });

  // Menguji route yang tidak ditemukan
  testWidgets('Displays error page for invalid route', (tester) async {
    final router = AppRouter.createRouter(initialLocation: '/invalid-route');

    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    await tester.pumpAndSettle();

    expect(find.text('404'), findsOneWidget);
    expect(find.text('Halaman tidak ditemukan'), findsOneWidget);
  });
}
