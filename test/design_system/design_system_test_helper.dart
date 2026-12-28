import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rideon/core/theme/app_theme.dart';
import 'package:rideon/core/theme/theme_provider.dart';
import 'package:rideon/dev/design_system/pages/design_system_page.dart';

// Menyiapkan ukuran layar pengujian
Future<void> configureTestScreen(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(430, 932));

  addTearDown(() async {
    await tester.binding.setSurfaceSize(null);
  });
}

// Menampilkan widget dengan tema RIDEON
Future<void> pumpPreviewWidget(
  WidgetTester tester,
  Widget child, {
  ThemeMode themeMode = ThemeMode.light,
}) async {
  await configureTestScreen(tester);

  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    ),
  );

  await tester.pump();
}

// Menampilkan halaman Design System lengkap
Future<void> pumpDesignSystemPage(
  WidgetTester tester, {
  ThemeMode themeMode = ThemeMode.light,
}) async {
  await configureTestScreen(tester);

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
            home: const DesignSystemPage(),
          );
        },
      ),
    ),
  );

  await tester.pump();
}

// Mengarahkan scroll menuju widget target
Future<void> scrollToPreview(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      350,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 100,
    );
  }

  await tester.ensureVisible(finder);
  await tester.pump();
}

// Menekan widget setelah memastikan posisinya terlihat
Future<void> tapPreview(WidgetTester tester, Finder finder) async {
  await scrollToPreview(tester, finder);

  await tester.tap(finder);
  await tester.pump();
}

// Menyelesaikan animasi menggunakan beberapa frame
Future<void> finishPreviewAnimation(WidgetTester tester) async {
  // Memulai frame animasi
  await tester.pump();

  // Menjalankan animasi secara bertahap
  for (var frame = 0; frame < 10; frame++) {
    await tester.pump(const Duration(milliseconds: 100));
  }

  // Menyelesaikan rebuild dan penghapusan route
  await tester.pump();
  await tester.pump();
}

// Menghapus widget dan membersihkan proses pengujian
Future<void> disposePreview(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());

  await tester.pump();
}
