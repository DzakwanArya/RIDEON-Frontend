import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rideon/core/theme/app_theme.dart';
import 'package:rideon/core/theme/theme_provider.dart';
import 'package:rideon/dev/design_system/pages/design_system_page.dart';

const Size _screenSize = Size(430, 932);

const String _openPageLabel = 'Buka Design System';
const String _pageTitle = 'Design System';
const String _themeMenuLabel = 'Ubah tema';

const List<String> _themeOptions = ['Light Mode', 'Dark Mode', 'System Mode'];

// Menyiapkan halaman dengan semantics bawaan widget testing
Future<void> _pumpNavigationPage(
  WidgetTester tester,
  ThemeMode themeMode,
) async {
  await tester.binding.setSurfaceSize(_screenSize);

  // Membersihkan widget dan mengembalikan ukuran layar
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.binding.setSurfaceSize(null);
  });

  // Menyiapkan preferensi tema
  SharedPreferences.setMockInitialValues({'theme_mode': themeMode.name});

  final themeProvider = ThemeProvider();
  await themeProvider.loadTheme();

  await tester.pumpWidget(
    ChangeNotifierProvider<ThemeProvider>(
      create: (_) => themeProvider,
      child: Consumer<ThemeProvider>(
        builder: (context, provider, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: provider.themeMode,
            home: Scaffold(
              body: Center(
                child: Builder(
                  builder: (context) {
                    return ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const DesignSystemPage(),
                          ),
                        );
                      },
                      child: const Text(_openPageLabel),
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    ),
  );

  await tester.pump();

  // Membuka halaman Design System
  await tester.tap(find.text(_openPageLabel));
  await _finishAnimation(tester);

  expect(find.byType(DesignSystemPage), findsOneWidget);

  expect(find.text(_pageTitle), findsOneWidget);

  // Memastikan tema sesuai skenario pengujian
  final context = tester.element(find.byType(DesignSystemPage));

  expect(
    Theme.of(context).brightness,
    themeMode == ThemeMode.dark ? Brightness.dark : Brightness.light,
  );
}

// Menyelesaikan animasi tanpa pumpAndSettle
Future<void> _finishAnimation(WidgetTester tester) async {
  await tester.pump();

  for (int i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }

  await tester.pump();
  await tester.pump();
}

// Mencari tombol kembali pada AppBar
Finder _findBackButton() {
  return find.descendant(
    of: find.byType(AppBar),
    matching: find.byType(BackButton),
  );
}

// Mencari tombol menu pengaturan tema
Finder _findThemeMenuButton() {
  return find.descendant(
    of: find.byType(PopupMenuButton<ThemeMode>),
    matching: find.byType(IconButton),
  );
}

// Mengambil informasi dari semantic node
SemanticsData _getSemanticsData(WidgetTester tester, Finder finder) {
  expect(finder, findsOneWidget);

  final node = tester.getSemantics(finder);

  return node.getSemanticsData();
}

// Memeriksa label atau tooltip aksesibilitas
void _expectAccessibleLabel(SemanticsData data, String expectedLabel) {
  final accessibleText = [data.label, data.tooltip].join(' ').trim();

  expect(
    accessibleText.toLowerCase(),
    contains(expectedLabel.toLowerCase()),
    reason: 'Komponen harus memiliki label aksesibilitas.',
  );
}

// Memastikan semantic node menyediakan aksi tap
void _expectTapAction(SemanticsData data) {
  expect(
    data.hasAction(SemanticsAction.tap),
    isTrue,
    reason: 'Komponen harus menyediakan semantic tap action.',
  );
}

// Menampilkan informasi semantics pada terminal
void _printSemantics(
  String modeName,
  String componentName,
  SemanticsData data,
) {
  debugPrint('$modeName - $componentName Label: ${data.label}');

  debugPrint('$modeName - $componentName Tooltip: ${data.tooltip}');

  debugPrint(
    '$modeName - $componentName Tap Action: '
    '${data.hasAction(SemanticsAction.tap)}',
  );
}

// Menjalankan aksi tap melalui semantic node
Future<void> _performSemanticTap(WidgetTester tester, Finder finder) async {
  expect(finder, findsOneWidget);

  final node = tester.getSemantics(finder);

  expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);

  final semanticsOwner = node.owner;

  expect(semanticsOwner, isNotNull);

  semanticsOwner!.performAction(node.id, SemanticsAction.tap);

  await _finishAnimation(tester);
}

// Memastikan tidak ada rendering exception
void _expectNoException(WidgetTester tester) {
  expect(tester.takeException(), isNull);
}

void main() {
  group('SEM-01 Navigation Accessibility', () {
    for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
      final modeName = themeMode == ThemeMode.light
          ? 'Light Mode'
          : 'Dark Mode';

      // NAV-01: Label tombol kembali
      testWidgets('NAV-01 Back Button Semantic Label - $modeName', (
        tester,
      ) async {
        await _pumpNavigationPage(tester, themeMode);

        final backButton = _findBackButton();

        final context = tester.element(backButton);

        final expectedLabel = MaterialLocalizations.of(context)
            .backButtonTooltip;

        final data = _getSemanticsData(tester, backButton);

        _expectAccessibleLabel(data, expectedLabel);

        _printSemantics(modeName, 'Back Button', data);

        _expectNoException(tester);

        debugPrint('$modeName - Back Button Semantic Label: PASS');
      });

      // NAV-02: Navigasi melalui semantic tap
      testWidgets('NAV-02 Back Button Semantic Action - $modeName', (
        tester,
      ) async {
        await _pumpNavigationPage(tester, themeMode);

        final backButton = _findBackButton();

        final data = _getSemanticsData(tester, backButton);

        _expectTapAction(data);

        await _performSemanticTap(tester, backButton);

        expect(find.byType(DesignSystemPage), findsNothing);

        expect(find.text(_openPageLabel), findsOneWidget);

        _expectNoException(tester);

        debugPrint('$modeName - Back Button Semantic Tap: PASS');

        debugPrint('$modeName - Back Navigation: PASS');
      });

      // NAV-03: Label menu pengaturan tema
      testWidgets('NAV-03 Theme Menu Semantic Label - $modeName', (
        tester,
      ) async {
        await _pumpNavigationPage(tester, themeMode);

        final themeButton = _findThemeMenuButton();

        final data = _getSemanticsData(tester, themeButton);

        _expectAccessibleLabel(data, _themeMenuLabel);

        _printSemantics(modeName, 'Theme Menu', data);

        _expectNoException(tester);

        debugPrint('$modeName - Theme Menu Semantic Label: PASS');
      });

      // NAV-04: Membuka menu melalui semantic tap
      testWidgets('NAV-04 Theme Menu Semantic Action - $modeName', (
        tester,
      ) async {
        await _pumpNavigationPage(tester, themeMode);

        final themeButton = _findThemeMenuButton();

        final data = _getSemanticsData(tester, themeButton);

        _expectTapAction(data);

        await _performSemanticTap(tester, themeButton);

        for (final option in _themeOptions) {
          expect(find.text(option), findsOneWidget);
        }

        _expectNoException(tester);

        debugPrint('$modeName - Theme Menu Semantic Tap: PASS');

        debugPrint('$modeName - Theme Menu Open: PASS');
      });

      // NAV-05: Label dan aksi setiap pilihan tema
      testWidgets('NAV-05 Theme Options Accessibility - $modeName', (
        tester,
      ) async {
        await _pumpNavigationPage(tester, themeMode);

        await _performSemanticTap(tester, _findThemeMenuButton());

        for (final option in _themeOptions) {
          final menuItem = find.ancestor(
            of: find.text(option),
            matching: find.byType(PopupMenuItem<ThemeMode>),
          );

          final data = _getSemanticsData(tester, menuItem);

          _expectAccessibleLabel(data, option);

          _expectTapAction(data);

          debugPrint('$modeName - $option Semantic Label: PASS');

          debugPrint('$modeName - $option Semantic Action: PASS');
        }

        final popupMenu = tester.widget<PopupMenuButton<ThemeMode>>(
          find.byType(PopupMenuButton<ThemeMode>),
        );

        expect(popupMenu.initialValue, themeMode);

        _expectNoException(tester);

        debugPrint('$modeName - Theme Options: 3/3 PASS');

        debugPrint('$modeName - Active Theme Configuration: PASS');
      });

      // NAV-06: Pemilihan tema dan pemulihan navigasi
      testWidgets('NAV-06 Navigation Recovery - $modeName', (tester) async {
        await _pumpNavigationPage(tester, themeMode);

        await _performSemanticTap(tester, _findThemeMenuButton());

        final targetMode = themeMode == ThemeMode.light
            ? ThemeMode.dark
            : ThemeMode.light;

        final targetLabel = targetMode == ThemeMode.dark
            ? 'Dark Mode'
            : 'Light Mode';

        final targetMenuItem = find.ancestor(
          of: find.text(targetLabel),
          matching: find.byType(PopupMenuItem<ThemeMode>),
        );

        await _performSemanticTap(tester, targetMenuItem);

        expect(find.byType(PopupMenuItem<ThemeMode>), findsNothing);

        final pageContext = tester.element(find.byType(DesignSystemPage));

        final themeProvider = pageContext.read<ThemeProvider>();

        expect(themeProvider.themeMode, targetMode);

        expect(
          Theme.of(pageContext).brightness,
          targetMode == ThemeMode.dark ? Brightness.dark : Brightness.light,
        );

        debugPrint('$modeName - Semantic Theme Selection: PASS');

        debugPrint('$modeName - Theme Update: PASS');

        final backButton = _findBackButton();

        _expectTapAction(_getSemanticsData(tester, backButton));

        await _performSemanticTap(tester, backButton);

        expect(find.byType(DesignSystemPage), findsNothing);

        expect(find.text(_openPageLabel), findsOneWidget);

        _expectNoException(tester);

        debugPrint('$modeName - Navigation Recovery: PASS');
      });
    }
  });
}
