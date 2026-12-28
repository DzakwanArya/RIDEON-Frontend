import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rideon/core/theme/app_theme.dart';
import 'package:rideon/core/theme/theme_provider.dart';
import 'package:rideon/dev/design_system/pages/design_system_page.dart';
import 'package:rideon/shared/widgets/app_button.dart';
import 'package:rideon/shared/widgets/app_card.dart';
import 'package:rideon/shared/widgets/app_loading.dart';
import 'package:rideon/shared/widgets/app_text_field.dart';

import 'design_system_test_helper.dart';

// Data awal untuk pengujian state preservation.
const _initialNote = 'Pendapatan hari ini';
const _updatedNote = 'Pendapatan setelah loading';

// Key untuk menemukan komponen secara spesifik.
const _buttonKey = ValueKey('overlay-background-button');
const _inputKey = ValueKey('overlay-background-input');
const _cardKey = ValueKey('overlay-background-card');

// Menyimpan state dan jumlah callback pengujian.
class _OverlayTestController {
  final ValueNotifier<bool> isLoading = ValueNotifier(false);

  final TextEditingController textController = TextEditingController(
    text: _initialNote,
  );

  final FocusNode focusNode = FocusNode();

  int buttonCount = 0;
  int cardCount = 0;
  int inputChangeCount = 0;

  void dispose() {
    isLoading.dispose();
    textController.dispose();
    focusNode.dispose();
  }
}

// Membuat halaman pengujian loading overlay.
Future<_OverlayTestController> _pumpOverlayTestPage(
  WidgetTester tester,
  ThemeMode themeMode,
) async {
  final controller = _OverlayTestController();

  await tester.binding.setSurfaceSize(const Size(430, 932));

  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
    await tester.binding.setSurfaceSize(null);
  });

  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: Scaffold(
        body: SafeArea(
          child: ValueListenableBuilder<bool>(
            valueListenable: controller.isLoading,
            builder: (context, isLoading, child) {
              return AppLoadingOverlay(
                isLoading: isLoading,
                message: 'Memproses...',
                subtitle: 'Mohon tunggu sebentar',
                child: child!,
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppButton(
                    key: _buttonKey,
                    label: 'Simpan Pendapatan',
                    icon: Icons.save_outlined,
                    onPressed: () {
                      controller.buttonCount++;
                    },
                  ),
                  const SizedBox(height: 24),
                  AppTextField(
                    key: _inputKey,
                    controller: controller.textController,
                    focusNode: controller.focusNode,
                    label: 'Catatan',
                    hint: 'Masukkan catatan',
                    onChanged: (_) {
                      controller.inputChangeCount++;
                    },
                  ),
                  const SizedBox(height: 24),
                  AppCard(
                    key: _cardKey,
                    onTap: () {
                      controller.cardCount++;
                    },
                    child: const SizedBox(
                      height: 80,
                      child: Center(child: Text('Detail Pendapatan')),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  await tester.pump();

  return controller;
}

// Mengambil tombol Material di dalam AppButton.
Finder _findBackgroundButton() {
  return find.descendant(
    of: find.byKey(_buttonKey),
    matching: find.byWidgetPredicate((widget) => widget is ButtonStyleButton),
  );
}

// Mengambil EditableText di dalam AppTextField.
Finder _findBackgroundInput() {
  return find.descendant(
    of: find.byKey(_inputKey),
    matching: find.byType(EditableText),
  );
}

// Mengambil area interaktif AppCard.
Finder _findBackgroundCard() {
  return find.descendant(
    of: find.byKey(_cardKey),
    matching: find.byWidgetPredicate(
      (widget) => widget is InkWell && widget.onTap != null,
    ),
  );
}

// Menemukan barrier milik AppLoadingOverlay.
Finder _findOverlayBarrier() {
  return find.descendant(
    of: find.byType(AppLoadingOverlay),
    matching: find.byType(ModalBarrier),
  );
}

// Menunggu frame tanpa pumpAndSettle saat spinner aktif.
Future<void> _pumpFrames(WidgetTester tester) async {
  await tester.pump();

  for (var frame = 0; frame < 5; frame++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

// Mengubah status loading secara terkontrol.
Future<void> _setLoading(
  WidgetTester tester,
  _OverlayTestController controller,
  bool value,
) async {
  if (value) {
    controller.focusNode.unfocus();
  }

  controller.isLoading.value = value;

  await _pumpFrames(tester);
}

// Menghasilkan lima titik sentuhan pada komponen.
Map<String, Offset> _getTouchPoints(Rect rect) {
  const inset = 4.0;

  return {
    'Tengah': rect.center,
    'Atas': Offset(rect.center.dx, rect.top + inset),
    'Bawah': Offset(rect.center.dx, rect.bottom - inset),
    'Kiri': Offset(rect.left + inset, rect.center.dy),
    'Kanan': Offset(rect.right - inset, rect.center.dy),
  };
}

// Membuka Design System melalui route pengujian.
Future<ThemeProvider> _pumpOverlayPreview(
  WidgetTester tester,
  ThemeMode themeMode,
) async {
  await tester.binding.setSurfaceSize(const Size(430, 932));

  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.binding.setSurfaceSize(null);
  });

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
                      child: const Text('Buka Design System'),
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

  await tester.tap(find.text('Buka Design System'));

  await finishPreviewAnimation(tester);

  expect(find.byType(DesignSystemPage), findsOneWidget);

  return themeProvider;
}

// Memulai simulasi overlay pada halaman preview.
Future<void> _startPreviewLoading(WidgetTester tester) async {
  final trigger = find.text('Simulasi Loading Overlay');

  await scrollToPreview(tester, trigger);

  await tester.tap(trigger);
  await tester.pump();

  expect(_findOverlayBarrier(), findsOneWidget);
}

// Menyelesaikan timer simulasi pada halaman preview.
Future<void> _finishPreviewLoading(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 4));

  await finishPreviewAnimation(tester);

  expect(_findOverlayBarrier(), findsNothing);
}

void main() {
  group('TTV-06 Loading Overlay Interaction Verification', () {
    for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
      final themeName = themeMode == ThemeMode.light
          ? 'Light Mode'
          : 'Dark Mode';

      // OVL-01: Interaksi sebelum loading.
      testWidgets('OVL-01 Background dapat berinteraksi - $themeName', (
        tester,
      ) async {
        final controller = await _pumpOverlayTestPage(tester, themeMode);

        expect(_findOverlayBarrier(), findsNothing);

        await tester.tap(_findBackgroundButton());
        await tester.pump();

        await tester.tap(_findBackgroundCard());
        await tester.pump();

        await tester.enterText(_findBackgroundInput(), 'Catatan baru');

        await tester.pump();

        expect(controller.buttonCount, 1);
        expect(controller.cardCount, 1);
        expect(controller.textController.text, 'Catatan baru');
        expect(controller.inputChangeCount, greaterThan(0));

        debugPrint('$themeName - Initial Interaction: PASS');
      });

      // OVL-02: Memastikan barrier aktif dan tidak dismissible.
      testWidgets('OVL-02 Loading barrier aktif - $themeName', (tester) async {
        final controller = await _pumpOverlayTestPage(tester, themeMode);

        await _setLoading(tester, controller, true);

        expect(_findOverlayBarrier(), findsOneWidget);

        final barrier = tester.widget<ModalBarrier>(_findOverlayBarrier());

        expect(barrier.dismissible, isFalse);

        expect(find.text('Memproses...'), findsOneWidget);

        expect(find.text('Mohon tunggu sebentar'), findsOneWidget);

        await tester.tapAt(const Offset(10, 10));
        await tester.pump();

        expect(_findOverlayBarrier(), findsOneWidget);

        expect(controller.isLoading.value, isTrue);

        await _setLoading(tester, controller, false);

        debugPrint('$themeName - Modal Barrier: PASS');
      });

      // OVL-03: Memblokir lima titik sentuhan tombol.
      testWidgets('OVL-03 Background button diblokir - $themeName', (
        tester,
      ) async {
        final controller = await _pumpOverlayTestPage(tester, themeMode);

        final points = _getTouchPoints(tester.getRect(_findBackgroundButton()));

        await _setLoading(tester, controller, true);

        for (final point in points.entries) {
          await tester.tapAt(point.value);
          await tester.pump();

          expect(controller.buttonCount, 0);

          debugPrint('$themeName - Button ${point.key}: BLOCKED');
        }

        await _setLoading(tester, controller, false);
      });

      // OVL-04: Memblokir fokus baru pada input.
      testWidgets('OVL-04 Background input diblokir - $themeName', (
        tester,
      ) async {
        final controller = await _pumpOverlayTestPage(tester, themeMode);

        final points = _getTouchPoints(tester.getRect(_findBackgroundInput()));

        await _setLoading(tester, controller, true);

        for (final point in points.entries) {
          await tester.tapAt(point.value);
          await tester.pump();

          expect(controller.focusNode.hasFocus, isFalse);
          expect(controller.textController.text, _initialNote);
          expect(controller.inputChangeCount, 0);

          debugPrint('$themeName - Input ${point.key}: BLOCKED');
        }

        await _setLoading(tester, controller, false);
      });

      // OVL-05: Memblokir lima titik sentuhan card.
      testWidgets('OVL-05 Background card diblokir - $themeName', (
        tester,
      ) async {
        final controller = await _pumpOverlayTestPage(tester, themeMode);

        final points = _getTouchPoints(tester.getRect(_findBackgroundCard()));

        await _setLoading(tester, controller, true);

        for (final point in points.entries) {
          await tester.tapAt(point.value);
          await tester.pump();

          expect(controller.cardCount, 0);

          debugPrint('$themeName - Card ${point.key}: BLOCKED');
        }

        await _setLoading(tester, controller, false);
      });

      // OVL-06: Mencegah callback tambahan saat loading.
      testWidgets('OVL-06 Repeated tap protection - $themeName', (
        tester,
      ) async {
        final controller = await _pumpOverlayTestPage(tester, themeMode);

        final buttonCenter = tester.getCenter(_findBackgroundButton());

        await tester.tapAt(buttonCenter);
        await tester.pump();

        expect(controller.buttonCount, 1);

        await _setLoading(tester, controller, true);

        for (var index = 0; index < 10; index++) {
          await tester.tapAt(buttonCenter);
          await tester.pump();

          expect(controller.buttonCount, 1);
        }

        expect(_findOverlayBarrier(), findsOneWidget);

        await _setLoading(tester, controller, false);

        debugPrint('$themeName - Repeated Tap: 10/10 BLOCKED');
      });

      // OVL-07: Mengembalikan interaksi setelah loading.
      testWidgets('OVL-07 Interaction recovery - $themeName', (tester) async {
        final controller = await _pumpOverlayTestPage(tester, themeMode);

        await _setLoading(tester, controller, true);

        expect(_findOverlayBarrier(), findsOneWidget);

        await _setLoading(tester, controller, false);

        expect(_findOverlayBarrier(), findsNothing);

        await tester.tap(_findBackgroundButton());
        await tester.pump();

        await tester.tap(_findBackgroundCard());
        await tester.pump();

        await tester.tap(_findBackgroundInput());
        await tester.pump();

        expect(controller.buttonCount, 1);
        expect(controller.cardCount, 1);
        expect(controller.focusNode.hasFocus, isTrue);

        await tester.enterText(_findBackgroundInput(), _updatedNote);

        await tester.pump();

        expect(controller.textController.text, _updatedNote);

        debugPrint('$themeName - Interaction Recovery: PASS');
      });

      // OVL-08: Memastikan data tetap utuh.
      testWidgets('OVL-08 Input state preservation - $themeName', (
        tester,
      ) async {
        final controller = await _pumpOverlayTestPage(tester, themeMode);

        await tester.enterText(_findBackgroundInput(), _updatedNote);

        await tester.pump();

        final previousChangeCount = controller.inputChangeCount;

        for (var cycle = 0; cycle < 3; cycle++) {
          await _setLoading(tester, controller, true);

          expect(controller.textController.text, _updatedNote);

          expect(controller.inputChangeCount, previousChangeCount);

          await _setLoading(tester, controller, false);

          expect(controller.textController.text, _updatedNote);

          expect(controller.inputChangeCount, previousChangeCount);
        }

        debugPrint('$themeName - State Preservation: 3/3 PASS');
      });

      // OVL-09: Melindungi menu tema selama loading.
      testWidgets('OVL-09 Theme menu protection - $themeName', (tester) async {
        final themeProvider = await _pumpOverlayPreview(tester, themeMode);

        final themeMenu = find.descendant(
          of: find.byType(AppBar),
          matching: find.byType(PopupMenuButton<ThemeMode>),
        );

        expect(themeMenu, findsOneWidget);

        final menuCenter = tester.getCenter(themeMenu);

        await _startPreviewLoading(tester);

        final menu = tester.widget<PopupMenuButton<ThemeMode>>(themeMenu);

        expect(menu.enabled, isFalse);

        await tester.tapAt(menuCenter);
        await tester.pump();

        expect(find.text('Light Mode'), findsNothing);
        expect(find.text('Dark Mode'), findsNothing);
        expect(find.text('System Mode'), findsNothing);

        expect(themeProvider.themeMode, themeMode);

        await _finishPreviewLoading(tester);

        final restoredMenu = tester.widget<PopupMenuButton<ThemeMode>>(
          themeMenu,
        );

        expect(restoredMenu.enabled, isTrue);

        await tester.tap(themeMenu);
        await finishPreviewAnimation(tester);

        expect(find.text('Light Mode'), findsOneWidget);
        expect(find.text('Dark Mode'), findsOneWidget);
        expect(find.text('System Mode'), findsOneWidget);

        final context = tester.element(find.byType(DesignSystemPage));

        Navigator.of(context).pop();

        await finishPreviewAnimation(tester);

        expect(find.byType(DesignSystemPage), findsOneWidget);

        debugPrint('$themeName - Theme Menu Protection: PASS');
      });

      // OVL-10: Melindungi navigasi kembali saat loading.
      testWidgets('OVL-10 Back navigation protection - $themeName', (
        tester,
      ) async {
        await _pumpOverlayPreview(tester, themeMode);

        final backButton = find.descendant(
          of: find.byType(AppBar),
          matching: find.byType(BackButton),
        );

        expect(backButton, findsOneWidget);

        await _startPreviewLoading(tester);

        expect(backButton, findsNothing);

        // Mensimulasikan permintaan back dari sistem.
        await tester.binding.handlePopRoute();
        await tester.pump();

        expect(find.byType(DesignSystemPage), findsOneWidget);

        expect(_findOverlayBarrier(), findsOneWidget);

        await _finishPreviewLoading(tester);

        expect(backButton, findsOneWidget);

        await tester.tap(backButton);
        await finishPreviewAnimation(tester);

        expect(find.byType(DesignSystemPage), findsNothing);

        expect(find.text('Buka Design System'), findsOneWidget);

        debugPrint('$themeName - Back Navigation Protection: PASS');
      });
    }
  });
}
