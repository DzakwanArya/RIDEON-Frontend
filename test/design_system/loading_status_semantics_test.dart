import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rideon/core/theme/app_theme.dart';
import 'package:rideon/dev/design_system/pages/full_screen_loading_preview_page.dart';
import 'package:rideon/dev/design_system/widgets/interactive_empty_state_preview.dart';
import 'package:rideon/dev/design_system/widgets/interactive_retry_preview.dart';
import 'package:rideon/dev/design_system/widgets/loading_overlay_preview.dart';
import 'package:rideon/shared/widgets/app_button.dart';
import 'package:rideon/shared/widgets/app_loading.dart';

const _screenSize = Size(430, 932);

const _loadingMessage = 'Memuat laporan RIDEON...';
const _loadingSubtitle = 'Mohon tunggu sebentar';

const _backgroundLabel = 'Simpan Pendapatan';
const _backgroundContent = 'Ringkasan pendapatan driver';

const _overlayMessage = 'Menyimpan pendapatan...';
const _overlaySubtitle = 'Mohon tunggu sebentar';

// Mengatur ukuran layar pengujian
Future<void> _configureScreen(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(_screenSize);

  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.binding.setSurfaceSize(null);
  });
}

// Menyelesaikan animasi tanpa pumpAndSettle
Future<void> _finishAnimation(WidgetTester tester) async {
  await tester.pump();

  for (var index = 0; index < 10; index++) {
    await tester.pump(const Duration(milliseconds: 100));
  }

  await tester.pump();
  await tester.pump();
}

// Menampilkan widget menggunakan tema RIDEON
Future<void> _pumpWidget(
  WidgetTester tester, {
  required ThemeMode themeMode,
  required Widget child,
  bool scrollable = true,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: Scaffold(
        body: SafeArea(
          child: scrollable
              ? SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: SizedBox(width: double.infinity, child: child),
                )
              : child,
        ),
      ),
    ),
  );

  await tester.pump();

  final context = tester.element(find.byType(Scaffold).first);

  expect(
    Theme.of(context).brightness,
    themeMode == ThemeMode.dark ? Brightness.dark : Brightness.light,
  );
}

// Menormalisasi teks semantic
String _normalize(String value) {
  return value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}

// Mengumpulkan seluruh node dari semantic tree
List<SemanticsNode> _collectNodes(SemanticsNode root) {
  final nodes = <SemanticsNode>[root];

  root.visitChildren((child) {
    nodes.addAll(_collectNodes(child));
    return true;
  });

  return nodes;
}

// Mendapatkan semantic root halaman aktif
SemanticsNode _getRootNode(WidgetTester tester) {
  var node = tester.getSemantics(find.byType(Scaffold).last);

  while (node.parent is SemanticsNode) {
    node = node.parent!;
  }

  return node;
}

// Mengambil seluruh semantic node halaman
List<SemanticsNode> _getPageNodes(WidgetTester tester) {
  return _collectNodes(_getRootNode(tester));
}

// Menggabungkan informasi semantic sebuah node
String _nodeText(SemanticsNode node) {
  final data = node.getSemanticsData();

  return _normalize('${data.label} ${data.value} ${data.hint}');
}

// Menggabungkan informasi semantic halaman
String _pageText(WidgetTester tester) {
  return _getPageNodes(tester).map(_nodeText).join(' ');
}

// Mencari node berdasarkan semantic content
List<SemanticsNode> _findNodes(WidgetTester tester, String content) {
  final expected = _normalize(content);

  return _getPageNodes(tester)
      .where((node) => _nodeText(node).contains(expected))
      .toList();
}

// Memastikan informasi tersedia pada semantic tree
void _expectContent(WidgetTester tester, String content) {
  expect(
    _pageText(tester),
    contains(_normalize(content)),
    reason: 'Semantic content tidak ditemukan: $content',
  );

  debugPrint('Semantic content: $content — PASS');
}

// Memastikan informasi tidak tersedia pada semantic tree
void _expectNoContent(WidgetTester tester, String content) {
  expect(
    _pageText(tester),
    isNot(contains(_normalize(content))),
    reason: 'Semantic content masih tersedia: $content',
  );

  debugPrint('Semantic exclusion: $content — PASS');
}

// Mencetak informasi semantic node
void _printNode(SemanticsNode node) {
  final data = node.getSemanticsData();

  debugPrint('Node ID: ${node.id}');
  debugPrint('Label: ${data.label}');
  debugPrint('Value: ${data.value}');
  debugPrint('Hint: ${data.hint}');
  debugPrint('Role: ${data.role}');
  debugPrint('Minimum value: ${data.minValue}');
  debugPrint('Maximum value: ${data.maxValue}');
  debugPrint('Rect: ${node.rect}');
  debugPrint('Button: ${data.flagsCollection.isButton}');
  debugPrint('Enabled: ${data.flagsCollection.isEnabled.toBoolOrNull()}');
  debugPrint('Live region: ${data.flagsCollection.isLiveRegion}');
  debugPrint('Tap action: ${data.hasAction(SemanticsAction.tap)}');
}

// Mengambil node dengan role progressBar
List<SemanticsNode> _getProgressNodes(WidgetTester tester) {
  return _getPageNodes(tester).where((node) {
    final data = node.getSemanticsData();

    return data.role == SemanticsRole.progressBar;
  }).toList();
}

// Memastikan semantic progress sesuai format Flutter SDK
void _expectProgress(WidgetTester tester, String expected) {
  final nodes = _getProgressNodes(tester);

  debugPrint('===== PROGRESS SEMANTIC VERIFICATION =====');
  debugPrint('Expected value: "$expected"');
  debugPrint('Progress node count: ${nodes.length}');

  for (final node in nodes) {
    _printNode(node);
  }

  // Memastikan hanya ada satu progress bar
  expect(
    nodes,
    hasLength(1),
    reason: 'Semantic progress bar harus tersedia dan unik.',
  );

  final data = nodes.single.getSemanticsData();

  // Memeriksa nilai numerik dan rentang progress
  expect(data.role, SemanticsRole.progressBar);

  expect(
    data.value,
    expected,
    reason: 'Semantic progress harus bernilai $expected.',
  );

  expect(
    data.minValue,
    '0',
    reason: 'Minimum semantic progress harus bernilai 0.',
  );

  expect(
    data.maxValue,
    '100',
    reason: 'Maximum semantic progress harus bernilai 100.',
  );

  expect(
    data.hasAction(SemanticsAction.tap),
    isFalse,
    reason: 'Progress indicator tidak boleh memiliki tap action.',
  );

  debugPrint('Progress role: PASS');
  debugPrint('Progress value: $expected — PASS');
  debugPrint('Progress range: 0–100 — PASS');
  debugPrint('Progress tap action: false — PASS');
  debugPrint('===== END VERIFICATION =====');
}

// Memastikan nilai progress lama tidak tersedia
void _expectNoProgress(WidgetTester tester, String staleValue) {
  final staleNodes = _getProgressNodes(tester).where((node) {
    return node.getSemanticsData().value == staleValue;
  });

  expect(
    staleNodes,
    isEmpty,
    reason: 'Semantic progress lama $staleValue masih tersedia.',
  );

  debugPrint('Stale progress $staleValue exclusion: PASS');
}

// Mencari semantic node tombol
SemanticsNode _getButtonNode(WidgetTester tester, String label) {
  final nodes = _findNodes(tester, label).where((node) {
    return node.getSemanticsData().flagsCollection.isButton;
  }).toList();

  expect(nodes, hasLength(1), reason: 'Semantic button harus unik: $label');

  return nodes.single;
}

// Memeriksa enabled state dan semantic action
void _expectButtonState(SemanticsNode node, {required bool enabled}) {
  final data = node.getSemanticsData();

  expect(data.flagsCollection.isButton, isTrue);

  expect(data.flagsCollection.isEnabled.toBoolOrNull(), enabled);

  expect(data.hasAction(SemanticsAction.tap), enabled);

  _printNode(node);
}

// Menjalankan aksi tap melalui semantic owner
Future<void> _semanticTap(WidgetTester tester, SemanticsNode node) async {
  expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);

  final owner = node.owner;

  expect(owner, isNotNull);

  owner!.performAction(node.id, SemanticsAction.tap);

  await tester.pump();
}

// Menampilkan overlay dengan konten background
Widget _buildOverlay({
  required bool isLoading,
  required VoidCallback onPressed,
}) {
  return AppLoadingOverlay(
    isLoading: isLoading,
    message: _overlayMessage,
    subtitle: _overlaySubtitle,
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(_backgroundContent),
          const SizedBox(height: 16),
          AppButton(label: _backgroundLabel, onPressed: onPressed),
        ],
      ),
    ),
  );
}

// Memastikan tidak ada exception selama pengujian
void _expectNoException(WidgetTester tester) {
  expect(tester.takeException(), isNull);
}

void main() {
  for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
    final themeName = themeMode == ThemeMode.light ? 'Light Mode' : 'Dark Mode';

    group('$themeName Loading & Status Semantics', () {
      testWidgets('LDS-01 Circular indeterminate loading label', (
        tester,
      ) async {
        await _configureScreen(tester);

        await _pumpWidget(
          tester,
          themeMode: themeMode,
          child: const AppLoading(
            message: _loadingMessage,
            subtitle: _loadingSubtitle,
            variant: AppLoadingVariant.circular,
          ),
        );

        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        _expectContent(tester, _loadingMessage);
        _expectContent(tester, _loadingSubtitle);

        final indicator = tester.widget<CircularProgressIndicator>(
          find.byType(CircularProgressIndicator),
        );

        expect(indicator.value, isNull);

        _expectNoException(tester);
      });

      testWidgets('LDS-02 Linear indeterminate loading label', (tester) async {
        await _configureScreen(tester);

        await _pumpWidget(
          tester,
          themeMode: themeMode,
          child: const AppLoading(
            message: _loadingMessage,
            variant: AppLoadingVariant.linear,
          ),
        );

        expect(find.byType(LinearProgressIndicator), findsOneWidget);

        _expectContent(tester, _loadingMessage);

        final indicator = tester.widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        );

        expect(indicator.value, isNull);

        _expectNoException(tester);
      });

      testWidgets('LDS-03 Determinate loading progress value', (tester) async {
        await _configureScreen(tester);

        // Memeriksa circular dan linear progress
        for (final variant in AppLoadingVariant.values) {
          await _pumpWidget(
            tester,
            themeMode: themeMode,
            child: AppLoading(
              message: _loadingMessage,
              variant: variant,
              value: 0.65,
            ),
          );

          await tester.pump(const Duration(milliseconds: 300));

          _expectContent(tester, _loadingMessage);

          // Flutter menggunakan nilai numerik tanpa simbol persen
          _expectProgress(tester, '65');

          debugPrint('Variant: $variant — PASS');
        }

        _expectNoException(tester);
      });

      testWidgets('LDS-04 Dynamic progress semantic update', (tester) async {
        await _configureScreen(tester);

        var progress = 0.25;
        late StateSetter updateState;

        await _pumpWidget(
          tester,
          themeMode: themeMode,
          child: StatefulBuilder(
            builder: (context, setState) {
              updateState = setState;

              return AppLoading(
                message: _loadingMessage,
                variant: AppLoadingVariant.linear,
                value: progress,
              );
            },
          ),
        );

        await tester.pump(const Duration(milliseconds: 300));

        // Memeriksa nilai progress awal
        _expectProgress(tester, '25');

        updateState(() {
          progress = 0.75;
        });

        await _finishAnimation(tester);

        // Memeriksa progress terbaru dan menghapus nilai lama
        _expectProgress(tester, '75');
        _expectNoProgress(tester, '25');

        debugPrint('Progress update: 25% → 75% — PASS');

        _expectNoException(tester);
      });

      testWidgets('LDS-05 Loading without visible message', (tester) async {
        await _configureScreen(tester);

        await _pumpWidget(
          tester,
          themeMode: themeMode,
          child: const AppLoading(message: null, subtitle: null),
        );

        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        _expectContent(tester, 'Memuat');

        _expectNoException(tester);
      });

      testWidgets('LDS-06 Loading semantic label duplication', (tester) async {
        await _configureScreen(tester);

        await _pumpWidget(
          tester,
          themeMode: themeMode,
          child: const AppLoading(
            message: _loadingMessage,
            subtitle: _loadingSubtitle,
          ),
        );

        final content = _pageText(tester);

        final pattern = RegExp(RegExp.escape(_normalize(_loadingMessage)));

        final occurrences = pattern.allMatches(content).length;

        debugPrint('Loading label occurrences: $occurrences');

        for (final node in _findNodes(tester, _loadingMessage)) {
          _printNode(node);
        }

        // Pesan loading hanya boleh tersedia satu kali
        expect(
          occurrences,
          1,
          reason: 'Loading message tidak boleh terduplikasi.',
        );

        _expectContent(tester, _loadingSubtitle);

        _expectNoException(tester);
      });

      testWidgets('LDS-07 Loading semantic live region', (tester) async {
        await _configureScreen(tester);

        await _pumpWidget(
          tester,
          themeMode: themeMode,
          child: const AppLoading(
            message: _loadingMessage,
            subtitle: _loadingSubtitle,
          ),
        );

        final nodes = _findNodes(tester, _loadingMessage);

        expect(nodes, isNotEmpty);

        for (final node in nodes) {
          _printNode(node);
        }

        final liveRegionNodes = nodes.where(
          (node) => node.getSemanticsData().flagsCollection.isLiveRegion,
        );

        // Memastikan status loading mendukung live region
        expect(
          liveRegionNodes,
          isNotEmpty,
          reason: 'Loading message harus memiliki live region.',
        );

        debugPrint('Loading live region: PASS');

        _expectNoException(tester);
      });

      testWidgets('LDS-08 Full screen loading semantic content', (
        tester,
      ) async {
        await _configureScreen(tester);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            home: const AppFullScreenLoading(
              message: _loadingMessage,
              subtitle: _loadingSubtitle,
              showBrand: true,
            ),
          ),
        );

        await tester.pump();

        _expectContent(tester, 'RIDEON');
        _expectContent(tester, _loadingMessage);
        _expectContent(tester, _loadingSubtitle);

        expect(find.byType(AppFullScreenLoading), findsOneWidget);

        _expectNoException(tester);
      });

      testWidgets('LDS-09 Full screen loading semantic recovery', (
        tester,
      ) async {
        await _configureScreen(tester);

        bool? result;

        await _pumpWidget(
          tester,
          themeMode: themeMode,
          child: Builder(
            builder: (context) {
              return AppButton(
                label: 'Buka Loading Preview',
                onPressed: () async {
                  result = await Navigator.of(context).push<bool>(
                    MaterialPageRoute<bool>(
                      builder: (_) => const FullScreenLoadingPreviewPage(),
                    ),
                  );
                },
              );
            },
          ),
        );

        await _semanticTap(
          tester,
          _getButtonNode(tester, 'Buka Loading Preview'),
        );

        await _finishAnimation(tester);

        _expectContent(tester, 'Memuat data RIDEON...');
        _expectContent(tester, _loadingSubtitle);

        expect(find.byType(FullScreenLoadingPreviewPage), findsOneWidget);

        // Menyelesaikan timer simulasi
        await tester.pump(const Duration(seconds: 3));
        await _finishAnimation(tester);

        expect(result, isTrue);

        expect(find.byType(FullScreenLoadingPreviewPage), findsNothing);

        _expectNoContent(tester, 'Memuat data RIDEON...');

        final restoredButton = _getButtonNode(tester, 'Buka Loading Preview');

        _expectButtonState(restoredButton, enabled: true);

        debugPrint('Full screen semantic recovery: PASS');

        _expectNoException(tester);
      });

      testWidgets('LDS-10 Loading button semantic state transition', (
        tester,
      ) async {
        await _configureScreen(tester);

        var isLoading = false;
        var callbackCount = 0;

        late StateSetter updateState;

        await _pumpWidget(
          tester,
          themeMode: themeMode,
          child: StatefulBuilder(
            builder: (context, setState) {
              updateState = setState;

              return AppButton(
                label: _backgroundLabel,
                loadingLabel: 'Menyimpan pendapatan...',
                isLoading: isLoading,
                onPressed: () {
                  callbackCount++;

                  setState(() {
                    isLoading = true;
                  });
                },
              );
            },
          ),
        );

        final readyNode = _getButtonNode(tester, _backgroundLabel);

        _expectButtonState(readyNode, enabled: true);

        await _semanticTap(tester, readyNode);

        expect(callbackCount, 1);

        final loadingNode = _getButtonNode(tester, 'Menyimpan pendapatan...');

        _expectButtonState(loadingNode, enabled: false);

        // Memastikan tap selama loading tidak menambah callback
        await tester.tap(find.byType(AppButton), warnIfMissed: false);

        await tester.pump();

        expect(callbackCount, 1);

        updateState(() {
          isLoading = false;
        });

        await tester.pump();

        final restoredNode = _getButtonNode(tester, _backgroundLabel);

        _expectButtonState(restoredNode, enabled: true);

        await _semanticTap(tester, restoredNode);

        expect(callbackCount, 2);

        debugPrint('Loading button transition: PASS');

        _expectNoException(tester);
      });

      testWidgets('LDS-11 Overlay background semantic isolation', (
        tester,
      ) async {
        await _configureScreen(tester);

        var isLoading = false;
        var callbackCount = 0;

        late StateSetter updateState;

        await _pumpWidget(
          tester,
          themeMode: themeMode,
          scrollable: false,
          child: StatefulBuilder(
            builder: (context, setState) {
              updateState = setState;

              return _buildOverlay(
                isLoading: isLoading,
                onPressed: () => callbackCount++,
              );
            },
          ),
        );

        _expectContent(tester, _backgroundContent);

        _expectButtonState(
          _getButtonNode(tester, _backgroundLabel),
          enabled: true,
        );

        updateState(() {
          isLoading = true;
        });

        await tester.pump();

        _expectNoContent(tester, _backgroundContent);
        _expectNoContent(tester, _backgroundLabel);

        _expectContent(tester, _overlayMessage);

        expect(callbackCount, 0);

        debugPrint('Background semantic isolation: PASS');

        _expectNoException(tester);
      });

      testWidgets('LDS-12 Overlay loading semantic content', (tester) async {
        await _configureScreen(tester);

        await _pumpWidget(
          tester,
          themeMode: themeMode,
          scrollable: false,
          child: _buildOverlay(isLoading: true, onPressed: () {}),
        );

        _expectContent(tester, _overlayMessage);
        _expectContent(tester, _overlaySubtitle);

        _expectNoContent(tester, _backgroundLabel);

        expect(
          find.descendant(
            of: find.byType(AppLoadingOverlay),
            matching: find.byType(ModalBarrier),
          ),
          findsOneWidget,
        );

        _expectNoException(tester);
      });

      testWidgets('LDS-13 Overlay semantic recovery', (tester) async {
        await _configureScreen(tester);

        var isLoading = false;
        var callbackCount = 0;

        late StateSetter updateState;

        await _pumpWidget(
          tester,
          themeMode: themeMode,
          scrollable: false,
          child: StatefulBuilder(
            builder: (context, setState) {
              updateState = setState;

              return _buildOverlay(
                isLoading: isLoading,
                onPressed: () => callbackCount++,
              );
            },
          ),
        );

        // Memeriksa pemulihan selama tiga siklus
        for (var cycle = 1; cycle <= 3; cycle++) {
          updateState(() {
            isLoading = true;
          });

          await tester.pump();

          _expectNoContent(tester, _backgroundLabel);
          _expectContent(tester, _overlayMessage);

          updateState(() {
            isLoading = false;
          });

          await tester.pump();

          _expectNoContent(tester, _overlayMessage);
          _expectContent(tester, _backgroundContent);

          final restoredNode = _getButtonNode(tester, _backgroundLabel);

          _expectButtonState(restoredNode, enabled: true);

          await _semanticTap(tester, restoredNode);

          expect(callbackCount, cycle);

          debugPrint('Overlay recovery cycle $cycle: PASS');
        }

        _expectNoException(tester);
      });

      testWidgets('LDS-14 Dynamic overlay status semantics', (tester) async {
        await _configureScreen(tester);

        var status = LoadingOverlayPreviewStatus.ready;
        var successCount = 0;

        late StateSetter updateState;

        await _pumpWidget(
          tester,
          themeMode: themeMode,
          child: StatefulBuilder(
            builder: (context, setState) {
              updateState = setState;

              return LoadingOverlayPreview(
                isLoading: status == LoadingOverlayPreviewStatus.processing,
                status: status,
                successCount: successCount,
                onSimulate: () {
                  setState(() {
                    status = LoadingOverlayPreviewStatus.processing;
                  });
                },
                onReset: () {
                  setState(() {
                    status = LoadingOverlayPreviewStatus.ready;
                    successCount = 0;
                  });
                },
              );
            },
          ),
        );

        // Memastikan status berada pada viewport
        await tester.ensureVisible(find.text('Status: Ready'));

        await tester.pump();

        _expectContent(tester, 'Status: Ready');
        _expectContent(tester, 'Simulasi berhasil: 0 kali');

        updateState(() {
          status = LoadingOverlayPreviewStatus.processing;
        });

        await tester.pump();

        _expectContent(tester, 'Status: Processing');
        _expectNoContent(tester, 'Status: Ready');

        updateState(() {
          status = LoadingOverlayPreviewStatus.completed;
          successCount = 1;
        });

        await tester.pump();

        _expectContent(tester, 'Status: Penyimpanan berhasil');

        _expectContent(tester, 'Simulasi berhasil: 1 kali');

        _expectNoContent(tester, 'Status: Processing');

        final completedNodes = _findNodes(
          tester,
          'Status: Penyimpanan berhasil',
        );

        for (final node in completedNodes) {
          _printNode(node);
        }

        // Memastikan perubahan status mendukung live region
        expect(
          completedNodes.any(
            (node) => node.getSemanticsData().flagsCollection.isLiveRegion,
          ),
          isTrue,
          reason: 'Completed status harus memiliki live region.',
        );

        _expectNoException(tester);
      });

      testWidgets('LDS-15 Retry semantic transition', (tester) async {
        await _configureScreen(tester);

        await _pumpWidget(
          tester,
          themeMode: themeMode,
          child: const InteractiveRetryPreview(),
        );

        final retryButton = find.text('Coba Lagi');

        expect(retryButton, findsOneWidget);

        await tester.ensureVisible(retryButton);
        await tester.pump();

        _expectContent(tester, 'Koneksi bermasalah');

        await _semanticTap(tester, _getButtonNode(tester, 'Coba Lagi'));

        // Memeriksa semantic tree selama animasi transisi
        await tester.pump(const Duration(milliseconds: 100));

        _expectContent(tester, 'Menghubungkan kembali...');

        final staleRetryButtons = _findNodes(tester, 'Coba Lagi').where(
          (node) => node.getSemanticsData().hasAction(SemanticsAction.tap),
        );

        expect(staleRetryButtons, isEmpty);

        await tester.pump(const Duration(seconds: 3));
        await _finishAnimation(tester);

        _expectContent(tester, 'Koneksi berhasil');
        _expectNoContent(tester, 'Menghubungkan kembali...');

        debugPrint('Retry semantic transition: PASS');

        _expectNoException(tester);
      });

      testWidgets('LDS-16 Empty state semantic transition', (tester) async {
        await _configureScreen(tester);

        await _pumpWidget(
          tester,
          themeMode: themeMode,
          child: const InteractiveEmptyStatePreview(),
        );

        final addButton = find.text('Tambah Pendapatan');

        expect(addButton, findsOneWidget);

        await tester.ensureVisible(addButton);
        await tester.pump();

        _expectContent(tester, 'Belum ada pendapatan');

        await _semanticTap(tester, _getButtonNode(tester, 'Tambah Pendapatan'));

        // Memeriksa node lama ketika animasi masih berjalan
        await tester.pump(const Duration(milliseconds: 100));

        final staleNodes = _findNodes(tester, 'Tambah Pendapatan')
            .where(
              (node) => node.getSemanticsData().hasAction(SemanticsAction.tap),
            )
            .toList();

        final staleCount = staleNodes.length;

        debugPrint('Stale semantic action count: $staleCount');

        for (final node in staleNodes) {
          _printNode(node);
        }

        await _finishAnimation(tester);

        _expectContent(tester, 'Data Available');
        _expectContent(tester, 'Rp165.000');
        _expectNoContent(tester, 'Belum ada pendapatan');

        final resetButton = find.text('Reset Data');

        expect(resetButton, findsOneWidget);

        await tester.ensureVisible(resetButton);
        await tester.pump();

        await _semanticTap(tester, _getButtonNode(tester, 'Reset Data'));

        await _finishAnimation(tester);

        _expectContent(tester, 'Belum ada pendapatan');

        expect(
          staleCount,
          0,
          reason:
              'Tombol lama tidak boleh memiliki semantic '
              'tap action selama transisi.',
        );

        debugPrint('Empty state semantic transition: PASS');

        _expectNoException(tester);
      });
    });
  }
}
