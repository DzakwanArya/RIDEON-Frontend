import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rideon/core/theme/app_theme.dart';
import 'package:rideon/core/theme/theme_provider.dart';
import 'package:rideon/dev/design_system/pages/design_system_page.dart';

// Model konfigurasi viewport pengujian
class ResponsiveViewport {
  final String id;
  final String name;
  final Size size;

  const ResponsiveViewport({
    required this.id,
    required this.name,
    required this.size,
  });

  double get width => size.width;

  double get height => size.height;

  String get description => '$id $name (${width.toInt()}x${height.toInt()})';
}

// Daftar viewport utama RIDEON
const responsiveViewports = <ResponsiveViewport>[
  ResponsiveViewport(id: 'VP-01', name: 'Compact Phone', size: Size(320, 640)),
  ResponsiveViewport(id: 'VP-02', name: 'Small Phone', size: Size(360, 800)),
  ResponsiveViewport(id: 'VP-03', name: 'Medium Phone', size: Size(393, 873)),
  ResponsiveViewport(id: 'VP-04', name: 'Large Phone', size: Size(430, 932)),
  ResponsiveViewport(id: 'VP-05', name: 'Tablet', size: Size(768, 1024)),
];

// Tema yang digunakan dalam responsive testing
const responsiveThemeModes = <ThemeMode>[ThemeMode.light, ThemeMode.dark];

// Mendapatkan nama tema pengujian
String responsiveThemeName(ThemeMode themeMode) {
  return themeMode == ThemeMode.dark ? 'Dark Mode' : 'Light Mode';
}

// Menentukan brightness berdasarkan tema
Brightness responsiveBrightness(ThemeMode themeMode) {
  return themeMode == ThemeMode.dark ? Brightness.dark : Brightness.light;
}

// Mengatur FlutterView agar ukuran viewport dan MediaQuery sinkron
Future<void> configureResponsiveScreen(WidgetTester tester, Size size) async {
  final view = tester.view;

  // Mengembalikan konfigurasi setelah pengujian selesai
  addTearDown(() async {
    await tester.binding.setSurfaceSize(null);
    view.resetPhysicalSize();
    view.resetDevicePixelRatio();
  });

  // Menghapus override rendering surface sebelumnya
  await tester.binding.setSurfaceSize(null);

  // Menggunakan rasio 1:1 antara physical dan logical pixels
  view.devicePixelRatio = 1.0;
  view.physicalSize = size;

  // Memastikan konfigurasi FlutterView sesuai target
  final logicalSize = view.physicalSize / view.devicePixelRatio;

  expect(
    logicalSize.width,
    closeTo(size.width, 0.01),
    reason: 'Lebar logical viewport harus sesuai target.',
  );

  expect(
    logicalSize.height,
    closeTo(size.height, 0.01),
    reason: 'Tinggi logical viewport harus sesuai target.',
  );
}

// Menampilkan halaman Design System sesuai viewport dan tema
Future<void> pumpResponsiveDesignSystem(
  WidgetTester tester, {
  required Size size,
  required ThemeMode themeMode,
}) async {
  await configureResponsiveScreen(tester, size);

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
                    .copyWith(textScaler: TextScaler.noScaling),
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
}

// Menampilkan reusable widget pada viewport tertentu
Future<void> pumpResponsiveWidget(
  WidgetTester tester,
  Widget child, {
  required Size size,
  required ThemeMode themeMode,
  EdgeInsets padding = const EdgeInsets.all(20),
}) async {
  await configureResponsiveScreen(tester, size);

  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.noScaling),
          child: child!,
        );
      },
      home: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: padding,
            child: SizedBox(width: double.infinity, child: child),
          ),
        ),
      ),
    ),
  );

  await tester.pump();
}

// Mencari ListView utama halaman Design System
Finder responsivePageList() {
  return find
      .descendant(
        of: find.byType(DesignSystemPage),
        matching: find.byType(ListView),
      )
      .first;
}

// Mencari Scrollable pada ListView utama
Finder responsivePageScrollable() {
  return find
      .descendant(of: responsivePageList(), matching: find.byType(Scrollable))
      .first;
}

// Mendapatkan posisi scroll halaman
ScrollPosition responsiveScrollPosition(WidgetTester tester) {
  final scrollable = responsivePageScrollable();

  expect(scrollable, findsOneWidget);

  return tester.state<ScrollableState>(scrollable).position;
}

// Memastikan viewport sesuai konfigurasi
void expectResponsiveViewport(WidgetTester tester, Size expectedSize) {
  final page = find.byType(DesignSystemPage);

  expect(page, findsOneWidget);

  final context = tester.element(page);
  final actualSize = MediaQuery.sizeOf(context);

  final view = tester.view;
  final logicalSize = view.physicalSize / view.devicePixelRatio;

  // Memastikan ukuran FlutterView sesuai target
  expect(
    logicalSize.width,
    closeTo(expectedSize.width, 0.01),
    reason: 'Lebar FlutterView harus sesuai konfigurasi.',
  );

  expect(
    logicalSize.height,
    closeTo(expectedSize.height, 0.01),
    reason: 'Tinggi FlutterView harus sesuai konfigurasi.',
  );

  // Memastikan MediaQuery membaca ukuran yang sama
  expect(
    actualSize.width,
    closeTo(expectedSize.width, 0.01),
    reason: 'Lebar viewport harus sesuai konfigurasi.',
  );

  expect(
    actualSize.height,
    closeTo(expectedSize.height, 0.01),
    reason: 'Tinggi viewport harus sesuai konfigurasi.',
  );

  debugPrint(
    '[VIEWPORT] '
    'Expected: ${expectedSize.width.toInt()}x'
    '${expectedSize.height.toInt()} | '
    'MediaQuery: ${actualSize.width.toInt()}x'
    '${actualSize.height.toInt()} | '
    'FlutterView: ${logicalSize.width.toInt()}x'
    '${logicalSize.height.toInt()} | '
    'DPR: ${view.devicePixelRatio}',
  );
}

// Memastikan tema sesuai konfigurasi
void expectResponsiveTheme(WidgetTester tester, ThemeMode themeMode) {
  final page = find.byType(DesignSystemPage);

  expect(page, findsOneWidget);

  final context = tester.element(page);
  final actualBrightness = Theme.of(context).brightness;

  expect(
    actualBrightness,
    responsiveBrightness(themeMode),
    reason: 'Brightness harus sesuai tema pengujian.',
  );
}

// Memastikan widget berada dalam batas horizontal
void expectHorizontalBounds(
  WidgetTester tester,
  Finder finder, {
  required double minX,
  required double maxX,
  double tolerance = 0.5,
}) {
  expect(finder, findsOneWidget);

  final rect = tester.getRect(finder);

  expect(rect.width.isFinite, isTrue);
  expect(rect.height.isFinite, isTrue);
  expect(rect.width, greaterThan(0));
  expect(rect.height, greaterThan(0));

  expect(
    rect.left,
    greaterThanOrEqualTo(minX - tolerance),
    reason: 'Widget melewati batas kiri: $rect',
  );

  expect(
    rect.right,
    lessThanOrEqualTo(maxX + tolerance),
    reason: 'Widget melewati batas kanan: $rect',
  );
}

// Memastikan tidak terdapat layout exception
void expectNoResponsiveException(WidgetTester tester, {String? reason}) {
  expect(
    tester.takeException(),
    isNull,
    reason: reason ?? 'Tidak boleh terdapat layout exception.',
  );
}

// Menyelesaikan frame tanpa menunggu animasi loading terus-menerus
Future<void> finishResponsiveFrame(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump();
}

// Mengarahkan scroll menuju widget target
Future<void> scrollToResponsiveWidget(
  WidgetTester tester,
  Finder finder, {
  double delta = 250,
}) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      delta,
      scrollable: responsivePageScrollable(),
      maxScrolls: 150,
    );
  }

  await tester.ensureVisible(finder);

  await finishResponsiveFrame(tester);
}

// Mengembalikan posisi scroll ke awal halaman
Future<void> resetResponsiveScroll(WidgetTester tester) async {
  final position = responsiveScrollPosition(tester);

  position.jumpTo(position.minScrollExtent);

  await finishResponsiveFrame(tester);
}

// Membersihkan widget setelah pengujian
Future<void> disposeResponsiveWidget(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}
