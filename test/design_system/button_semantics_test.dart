import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rideon/core/theme/app_theme.dart';
import 'package:rideon/shared/widgets/app_button.dart';

const Size _screenSize = Size(430, 932);

const String _disabledLabel = 'Tidak Tersedia';
const String _nullCallbackLabel = 'Simpan Data';
const String _loadingLabel = 'Memproses...';
const String _customLoadingLabel = 'Menyimpan pendapatan...';
const String _recoveryLabel = 'Simpan Pendapatan';

// Menyimpan konfigurasi setiap varian tombol
class _ButtonScenario {
  final String id;
  final String name;
  final String label;
  final AppButtonVariant variant;
  final IconData icon;

  const _ButtonScenario({
    required this.id,
    required this.name,
    required this.label,
    required this.variant,
    required this.icon,
  });
}

const List<_ButtonScenario> _buttonScenarios = [
  _ButtonScenario(
    id: 'BTN-01',
    name: 'Primary Button',
    label: 'Tambah Pendapatan',
    variant: AppButtonVariant.primary,
    icon: Icons.add,
  ),
  _ButtonScenario(
    id: 'BTN-02',
    name: 'Secondary Button',
    label: 'Lihat Laporan',
    variant: AppButtonVariant.secondary,
    icon: Icons.bar_chart,
  ),
  _ButtonScenario(
    id: 'BTN-03',
    name: 'Outlined Button',
    label: 'Batalkan Transaksi',
    variant: AppButtonVariant.outlined,
    icon: Icons.close,
  ),
  _ButtonScenario(
    id: 'BTN-04',
    name: 'Text Button',
    label: 'Lihat Detail',
    variant: AppButtonVariant.text,
    icon: Icons.info_outline,
  ),
  _ButtonScenario(
    id: 'BTN-05',
    name: 'Danger Button',
    label: 'Hapus Data',
    variant: AppButtonVariant.danger,
    icon: Icons.delete_outline,
  ),
];

// Menyiapkan ukuran layar pengujian
Future<void> _configureScreen(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(_screenSize);

  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.binding.setSurfaceSize(null);
  });
}

// Menyiapkan AppButton dengan tema pengujian
Future<void> _pumpButton(
  WidgetTester tester, {
  required ThemeMode themeMode,
  required Widget child,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(width: double.infinity, child: child),
            ),
          ),
        ),
      ),
    ),
  );

  await _finishAnimation(tester);

  final context = tester.element(find.byType(AppButton));

  expect(
    Theme.of(context).brightness,
    themeMode == ThemeMode.dark ? Brightness.dark : Brightness.light,
  );
}

// Menyelesaikan animasi dengan durasi terbatas
Future<void> _finishAnimation(WidgetTester tester) async {
  await tester.pump();

  for (int i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }

  await tester.pump();
}

// Mencari Material Button di dalam AppButton
Finder _findMaterialButton() {
  return find.descendant(
    of: find.byType(AppButton),
    matching: find.byWidgetPredicate((widget) => widget is ButtonStyleButton),
  );
}

// Mengambil semantic node tombol
SemanticsNode _getButtonNode(WidgetTester tester) {
  final finder = _findMaterialButton();

  expect(finder, findsOneWidget);

  return tester.getSemantics(finder);
}

// Memastikan label aksesibilitas sesuai
void _expectAccessibleLabel(SemanticsData data, String expectedLabel) {
  final accessibleText = [data.label, data.tooltip].join(' ').trim();

  expect(
    accessibleText.toLowerCase(),
    contains(expectedLabel.toLowerCase()),
    reason: 'Label aksesibilitas tombol harus sesuai.',
  );
}

// Memeriksa semantics menggunakan API flagsCollection
void _expectButtonSemantics(
  WidgetTester tester, {
  required String expectedLabel,
  required bool isEnabled,
}) {
  final node = _getButtonNode(tester);
  final data = node.getSemanticsData();

  final flags = data.flagsCollection;
  final semanticEnabled = flags.isEnabled.toBoolOrNull();

  _expectAccessibleLabel(data, expectedLabel);

  // Memastikan komponen dikenali sebagai tombol
  expect(
    flags.isButton,
    isTrue,
    reason: 'Komponen harus memiliki semantic button role.',
  );

  // Nilai null menunjukkan enabled state tidak tersedia
  expect(
    semanticEnabled,
    isNotNull,
    reason: 'Tombol harus menyediakan enabled state.',
  );

  expect(
    semanticEnabled,
    isEnabled,
    reason: 'Semantic enabled state harus sesuai.',
  );

  // Memeriksa tap tanpa menolak aksi focus tambahan
  expect(
    data.hasAction(SemanticsAction.tap),
    isEnabled,
    reason: 'Semantic tap harus sesuai kondisi tombol.',
  );

  final materialButton = tester.widget<ButtonStyleButton>(
    _findMaterialButton(),
  );

  expect(
    materialButton.enabled,
    isEnabled,
    reason: 'Material Button dan semantic state harus sesuai.',
  );
}

// Menampilkan informasi semantic tombol
void _printButtonSemantics(
  WidgetTester tester,
  String modeName,
  String componentName,
) {
  final node = _getButtonNode(tester);
  final data = node.getSemanticsData();

  final flags = data.flagsCollection;
  final semanticEnabled = flags.isEnabled.toBoolOrNull();
  final semanticFocused = flags.isFocused.toBoolOrNull();

  debugPrint('$modeName - $componentName Label: ${data.label}');

  debugPrint('$modeName - $componentName Tooltip: ${data.tooltip}');

  debugPrint(
    '$modeName - $componentName Button Role: '
    '${flags.isButton}',
  );

  debugPrint(
    '$modeName - $componentName Has Enabled State: '
    '${semanticEnabled != null}',
  );

  debugPrint(
    '$modeName - $componentName Is Enabled: '
    '$semanticEnabled',
  );

  debugPrint(
    '$modeName - $componentName Is Focusable: '
    '${semanticFocused != null}',
  );

  debugPrint(
    '$modeName - $componentName Is Focused: '
    '$semanticFocused',
  );

  debugPrint(
    '$modeName - $componentName Focus Action: '
    '${data.hasAction(SemanticsAction.focus)}',
  );

  debugPrint(
    '$modeName - $componentName Tap Action: '
    '${data.hasAction(SemanticsAction.tap)}',
  );

  debugPrint('$modeName - $componentName Semantics: $data');
}

// Menjalankan aksi melalui semantic node
Future<void> _performSemanticTap(WidgetTester tester) async {
  final node = _getButtonNode(tester);
  final data = node.getSemanticsData();

  expect(data.hasAction(SemanticsAction.tap), isTrue);

  final semanticsOwner = node.owner;

  expect(semanticsOwner, isNotNull);

  semanticsOwner!.performAction(node.id, SemanticsAction.tap);

  await _finishAnimation(tester);
}

// Memastikan tombol tidak memiliki semantic tap
void _expectNoSemanticTap(WidgetTester tester) {
  final node = _getButtonNode(tester);
  final data = node.getSemanticsData();

  expect(
    data.hasAction(SemanticsAction.tap),
    isFalse,
    reason: 'Tombol nonaktif tidak boleh memiliki tap action.',
  );
}

// Memastikan tidak ada rendering exception
void _expectNoException(WidgetTester tester) {
  expect(tester.takeException(), isNull);
}

void main() {
  group('SEM-02 Button Semantic Labels', () {
    for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
      final modeName = themeMode == ThemeMode.light
          ? 'Light Mode'
          : 'Dark Mode';

      // BTN-01 sampai BTN-05: Varian tombol aktif
      for (final scenario in _buttonScenarios) {
        testWidgets('${scenario.id} ${scenario.name} Semantics - $modeName', (
          tester,
        ) async {
          await _configureScreen(tester);

          int callbackCount = 0;

          await _pumpButton(
            tester,
            themeMode: themeMode,
            child: AppButton(
              label: scenario.label,
              variant: scenario.variant,
              icon: scenario.icon,
              fullWidth: true,
              onPressed: () {
                callbackCount++;
              },
            ),
          );

          expect(find.text(scenario.label), findsOneWidget);

          _printButtonSemantics(tester, modeName, scenario.name);

          _expectButtonSemantics(
            tester,
            expectedLabel: scenario.label,
            isEnabled: true,
          );

          // Memastikan semantic tap memanggil callback
          for (int attempt = 1; attempt <= 2; attempt++) {
            await _performSemanticTap(tester);

            expect(callbackCount, attempt);
          }

          _expectNoException(tester);

          debugPrint(
            '$modeName - ${scenario.name} '
            'Semantic Label: PASS',
          );

          debugPrint(
            '$modeName - ${scenario.name} '
            'Button Role: PASS',
          );

          debugPrint(
            '$modeName - ${scenario.name} '
            'Enabled State: PASS',
          );

          debugPrint(
            '$modeName - ${scenario.name} '
            'Semantic Callback: $callbackCount/2 PASS',
          );
        });
      }

      // BTN-06: Tombol dengan disabled state
      testWidgets('BTN-06 Disabled Button Semantics - $modeName', (
        tester,
      ) async {
        await _configureScreen(tester);

        int callbackCount = 0;

        await _pumpButton(
          tester,
          themeMode: themeMode,
          child: AppButton(
            label: _disabledLabel,
            variant: AppButtonVariant.primary,
            icon: Icons.lock_outline,
            isDisabled: true,
            fullWidth: true,
            onPressed: () {
              callbackCount++;
            },
          ),
        );

        _printButtonSemantics(tester, modeName, 'Disabled Button');

        _expectButtonSemantics(
          tester,
          expectedLabel: _disabledLabel,
          isEnabled: false,
        );

        _expectNoSemanticTap(tester);

        // Memastikan sentuhan tidak menjalankan callback
        for (int attempt = 0; attempt < 5; attempt++) {
          await tester.tap(_findMaterialButton());

          await tester.pump();
        }

        expect(callbackCount, 0);

        _expectNoException(tester);

        debugPrint('$modeName - Disabled Button Label: PASS');

        debugPrint('$modeName - Disabled Button State: PASS');

        debugPrint('$modeName - Disabled Semantic Tap: BLOCKED');

        debugPrint('$modeName - Disabled Touch Attempts: 5/5 BLOCKED');
      });

      // BTN-07: Tombol tanpa callback
      testWidgets('BTN-07 Null Callback Semantics - $modeName', (tester) async {
        await _configureScreen(tester);

        await _pumpButton(
          tester,
          themeMode: themeMode,
          child: const AppButton(
            label: _nullCallbackLabel,
            variant: AppButtonVariant.primary,
            icon: Icons.save_outlined,
            fullWidth: true,
            onPressed: null,
          ),
        );

        _printButtonSemantics(tester, modeName, 'Null Callback Button');

        _expectButtonSemantics(
          tester,
          expectedLabel: _nullCallbackLabel,
          isEnabled: false,
        );

        _expectNoSemanticTap(tester);

        _expectNoException(tester);

        debugPrint('$modeName - Null Callback Label: PASS');

        debugPrint('$modeName - Null Callback Disabled State: PASS');

        debugPrint('$modeName - Null Callback Semantic Tap: BLOCKED');
      });

      // BTN-08: Tombol dalam kondisi loading
      testWidgets('BTN-08 Loading Button Semantics - $modeName', (
        tester,
      ) async {
        await _configureScreen(tester);

        int callbackCount = 0;

        await _pumpButton(
          tester,
          themeMode: themeMode,
          child: AppButton(
            label: _recoveryLabel,
            variant: AppButtonVariant.primary,
            icon: Icons.save_outlined,
            isLoading: true,
            fullWidth: true,
            onPressed: () {
              callbackCount++;
            },
          ),
        );

        expect(find.text(_loadingLabel), findsOneWidget);

        expect(find.text(_recoveryLabel), findsNothing);

        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        _printButtonSemantics(tester, modeName, 'Loading Button');

        _expectButtonSemantics(
          tester,
          expectedLabel: _loadingLabel,
          isEnabled: false,
        );

        _expectNoSemanticTap(tester);

        // Mencegah callback selama proses berlangsung
        for (int attempt = 0; attempt < 5; attempt++) {
          await tester.tap(_findMaterialButton());

          await tester.pump(const Duration(milliseconds: 100));
        }

        expect(callbackCount, 0);

        _expectNoException(tester);

        debugPrint('$modeName - Loading Semantic Label: PASS');

        debugPrint('$modeName - Loading Disabled State: PASS');

        debugPrint('$modeName - Loading Semantic Tap: BLOCKED');

        debugPrint('$modeName - Loading Touch Attempts: 5/5 BLOCKED');
      });

      // BTN-09: Label loading khusus
      testWidgets('BTN-09 Custom Loading Label - $modeName', (tester) async {
        await _configureScreen(tester);

        int callbackCount = 0;

        await _pumpButton(
          tester,
          themeMode: themeMode,
          child: AppButton(
            label: _recoveryLabel,
            variant: AppButtonVariant.primary,
            isLoading: true,
            loadingLabel: _customLoadingLabel,
            fullWidth: true,
            onPressed: () {
              callbackCount++;
            },
          ),
        );

        expect(find.text(_customLoadingLabel), findsOneWidget);

        expect(find.text(_loadingLabel), findsNothing);

        expect(find.text(_recoveryLabel), findsNothing);

        _printButtonSemantics(tester, modeName, 'Custom Loading Button');

        _expectButtonSemantics(
          tester,
          expectedLabel: _customLoadingLabel,
          isEnabled: false,
        );

        _expectNoSemanticTap(tester);

        expect(callbackCount, 0);

        _expectNoException(tester);

        debugPrint('$modeName - Custom Loading Label: PASS');

        debugPrint('$modeName - Custom Loading Disabled State: PASS');

        debugPrint('$modeName - Custom Loading Semantic Tap: BLOCKED');
      });

      // BTN-10: Pemulihan semantics setelah loading
      testWidgets('BTN-10 Semantic State Recovery - $modeName', (tester) async {
        await _configureScreen(tester);

        int callbackCount = 0;
        bool isLoading = false;

        late StateSetter updateButtonState;

        await _pumpButton(
          tester,
          themeMode: themeMode,
          child: StatefulBuilder(
            builder: (context, setState) {
              updateButtonState = setState;

              return AppButton(
                label: _recoveryLabel,
                variant: AppButtonVariant.primary,
                icon: Icons.save_outlined,
                isLoading: isLoading,
                fullWidth: true,
                onPressed: () {
                  callbackCount++;
                },
              );
            },
          ),
        );

        // Kondisi awal tombol aktif
        _printButtonSemantics(tester, modeName, 'Initial Button');

        _expectButtonSemantics(
          tester,
          expectedLabel: _recoveryLabel,
          isEnabled: true,
        );

        await _performSemanticTap(tester);

        expect(callbackCount, 1);

        debugPrint('$modeName - Initial Enabled Semantics: PASS');

        // Mengubah tombol menjadi loading
        updateButtonState(() {
          isLoading = true;
        });

        await _finishAnimation(tester);

        _printButtonSemantics(tester, modeName, 'Transition Loading Button');

        _expectButtonSemantics(
          tester,
          expectedLabel: _loadingLabel,
          isEnabled: false,
        );

        _expectNoSemanticTap(tester);

        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        expect(callbackCount, 1);

        debugPrint('$modeName - Loading State Transition: PASS');

        // Mengembalikan tombol menjadi aktif
        updateButtonState(() {
          isLoading = false;
        });

        await _finishAnimation(tester);

        _printButtonSemantics(tester, modeName, 'Recovered Button');

        _expectButtonSemantics(
          tester,
          expectedLabel: _recoveryLabel,
          isEnabled: true,
        );

        expect(find.byType(CircularProgressIndicator), findsNothing);

        expect(find.text(_loadingLabel), findsNothing);

        await _performSemanticTap(tester);

        expect(callbackCount, 2);

        _expectNoException(tester);

        debugPrint('$modeName - Enabled State Recovery: PASS');

        debugPrint('$modeName - Original Label Recovery: PASS');

        debugPrint('$modeName - Semantic Action Recovery: PASS');

        debugPrint('$modeName - Recovery Callback: $callbackCount/2 PASS');

        debugPrint('$modeName - Semantic State Recovery: 3/3 PASS');
      });
    }
  });
}
