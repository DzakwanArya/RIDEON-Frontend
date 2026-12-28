import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rideon/core/theme/app_theme.dart';
import 'package:rideon/dev/design_system/widgets/interactive_form_preview.dart';
import 'package:rideon/dev/design_system/widgets/interactive_retry_preview.dart';
import 'package:rideon/shared/widgets/app_error_state.dart';
import 'package:rideon/shared/widgets/app_text_field.dart';

const _screenSize = Size(430, 932);

const _fieldLabel = 'Nama Driver';
const _fieldError = 'Nama wajib diisi';

// Menyimpan pesan error setiap variant
const _errorTitles = <AppErrorStateVariant, String>{
  AppErrorStateVariant.general: 'Terjadi kesalahan',
  AppErrorStateVariant.network: 'Koneksi bermasalah',
  AppErrorStateVariant.server: 'Server sedang bermasalah',
  AppErrorStateVariant.timeout: 'Waktu koneksi habis',
  AppErrorStateVariant.unauthorized: 'Sesi tidak valid',
  AppErrorStateVariant.forbidden: 'Akses ditolak',
  AppErrorStateVariant.notFound: 'Data tidak ditemukan',
};

// Menyimpan deskripsi setiap variant
const _errorDescriptions = <AppErrorStateVariant, String>{
  AppErrorStateVariant.general:
      'Terjadi kesalahan yang tidak terduga. '
      'Silakan coba kembali.',
  AppErrorStateVariant.network:
      'Periksa koneksi internet kamu, '
      'kemudian coba kembali.',
  AppErrorStateVariant.server:
      'Layanan sedang mengalami gangguan. '
      'Silakan coba beberapa saat lagi.',
  AppErrorStateVariant.timeout:
      'Server membutuhkan waktu terlalu lama '
      'untuk merespons.',
  AppErrorStateVariant.unauthorized:
      'Silakan masuk kembali untuk '
      'melanjutkan aktivitas.',
  AppErrorStateVariant.forbidden:
      'Kamu tidak memiliki izin untuk '
      'mengakses informasi ini.',
  AppErrorStateVariant.notFound:
      'Data mungkin sudah dihapus '
      'atau tidak tersedia.',
};

// Menyelesaikan animasi dengan durasi terbatas
Future<void> _finishAnimation(WidgetTester tester) async {
  await tester.pump();

  for (var index = 0; index < 6; index++) {
    await tester.pump(const Duration(milliseconds: 100));
  }

  await tester.pump();
}

// Menampilkan widget dengan tema RIDEON
Future<void> _pumpWidget(
  WidgetTester tester, {
  required ThemeMode themeMode,
  required Widget child,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: SizedBox(width: double.infinity, child: child),
          ),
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

// Mengumpulkan seluruh semantic node
List<SemanticsNode> _collectNodes(SemanticsNode root) {
  final nodes = <SemanticsNode>[root];

  root.visitChildren((child) {
    nodes.addAll(_collectNodes(child));
    return true;
  });

  return nodes;
}

// Mendapatkan semantic tree halaman
List<SemanticsNode> _pageNodes(WidgetTester tester) {
  var root = tester.getSemantics(find.byType(Scaffold).last);

  while (root.parent is SemanticsNode) {
    root = root.parent!;
  }

  return _collectNodes(root);
}

// Menggabungkan informasi semantic node
String _nodeText(SemanticsNode node) {
  final data = node.getSemanticsData();

  return _normalize('${data.label} ${data.value} ${data.hint}');
}

// Mencari node berdasarkan isi semantic
List<SemanticsNode> _findNodes(WidgetTester tester, String content) {
  final expected = _normalize(content);

  return _pageNodes(tester)
      .where((node) => _nodeText(node).contains(expected))
      .toList();
}

// Mencetak informasi semantic untuk diagnosis
void _printNode(SemanticsNode node) {
  final data = node.getSemanticsData();

  debugPrint('Node ID: ${node.id}');
  debugPrint('Label: ${data.label}');
  debugPrint('Value: ${data.value}');
  debugPrint('Hint: ${data.hint}');
  debugPrint('Role: ${data.role}');
  debugPrint('Validation result: ${data.validationResult}');
  debugPrint('Text field: ${data.flagsCollection.isTextField}');
  debugPrint('Button: ${data.flagsCollection.isButton}');
  debugPrint(
    'Enabled: '
    '${data.flagsCollection.isEnabled.toBoolOrNull()}',
  );
  debugPrint('Live region: ${data.flagsCollection.isLiveRegion}');
  debugPrint('Tap action: ${data.hasAction(SemanticsAction.tap)}');
}

// Memastikan informasi tersedia pada semantic tree
void _expectContent(WidgetTester tester, String content) {
  final nodes = _findNodes(tester, content);

  expect(
    nodes,
    isNotEmpty,
    reason: 'Semantic content tidak ditemukan: $content',
  );

  debugPrint('Semantic content: $content — PASS');
}

// Memastikan informasi lama sudah dihapus
void _expectNoContent(WidgetTester tester, String content) {
  expect(
    _findNodes(tester, content),
    isEmpty,
    reason: 'Stale semantic content: $content',
  );

  debugPrint('Semantic exclusion: $content — PASS');
}

// Mendapatkan semantic node input tertentu
SemanticsNode _fieldNode(WidgetTester tester, String label) {
  final nodes = _findNodes(tester, label)
      .where((node) => node.getSemanticsData().flagsCollection.isTextField)
      .toList();

  expect(nodes, hasLength(1), reason: 'Semantic input harus unik: $label');

  return nodes.single;
}

// Memeriksa validation result input
void _expectValidation(
  WidgetTester tester,
  String label,
  SemanticsValidationResult expected,
) {
  final node = _fieldNode(tester, label);
  final data = node.getSemanticsData();

  _printNode(node);

  expect(
    data.validationResult,
    expected,
    reason: 'Validation result tidak sesuai: $label',
  );

  debugPrint('Validation result $label: $expected — PASS');
}

// Mendapatkan semantic node tombol aktif
SemanticsNode _buttonNode(WidgetTester tester, String label) {
  final nodes = _findNodes(
    tester,
    label,
  ).where((node) => node.getSemanticsData().flagsCollection.isButton).toList();

  expect(nodes, hasLength(1), reason: 'Semantic button harus unik: $label');

  return nodes.single;
}

// Menjalankan aksi melalui semantic tree
Future<void> _semanticTap(WidgetTester tester, String label) async {
  final target = find.text(label);

  expect(target, findsOneWidget);

  await tester.ensureVisible(target);
  await tester.pump();

  final node = _buttonNode(tester, label);

  expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);

  final owner = node.owner;

  expect(owner, isNotNull);

  owner!.performAction(node.id, SemanticsAction.tap);

  await tester.pump();
}

// Menampilkan input yang sedang diuji
Future<void> _enterField(WidgetTester tester, int index, String value) async {
  final finder = find.byType(EditableText).at(index);

  await tester.ensureVisible(finder);
  await tester.pump();

  await tester.enterText(finder, value);
  await _finishAnimation(tester);
}

// Memvalidasi input pada form
Future<void> _validate(
  WidgetTester tester,
  GlobalKey<FormState> key, {
  required bool expected,
}) async {
  expect(key.currentState!.validate(), expected);

  await _finishAnimation(tester);
}

// Menampilkan form sederhana untuk menguji validasi
Widget _buildValidationForm(
  GlobalKey<FormState> key, {
  bool twoFields = false,
}) {
  return Form(
    key: key,
    child: Column(
      children: [
        AppTextField(
          label: _fieldLabel,
          hint: 'Masukkan nama driver',
          validator: (value) {
            final name = value?.trim() ?? '';

            if (name.isEmpty) {
              return _fieldError;
            }

            if (name.length < 3) {
              return 'Nama minimal 3 karakter';
            }

            return null;
          },
        ),

        if (twoFields) ...[
          const SizedBox(height: 20),

          const AppTextField(
            label: 'Email Driver',
            hint: 'Masukkan email driver',
          ),
        ],
      ],
    ),
  );
}

// Memastikan pesan yang sedang tampil memiliki live region
void _expectLiveRegion(WidgetTester tester, String message) {
  final nodes = _findNodes(tester, message);

  expect(nodes, isNotEmpty);

  for (final node in nodes) {
    _printNode(node);
  }

  final liveNodes = nodes.where(
    (node) => node.getSemanticsData().flagsCollection.isLiveRegion,
  );

  expect(
    liveNodes,
    isNotEmpty,
    reason: 'Pesan harus memiliki live region: $message',
  );

  debugPrint('Live region: $message — PASS');
}

// Memastikan konten dapat dibaca setelah scroll
Future<void> _expectVisibleContent(WidgetTester tester, String message) async {
  final finder = find.text(message);

  expect(finder, findsOneWidget);

  await tester.ensureVisible(finder);
  await _finishAnimation(tester);

  _expectContent(tester, message);
}

void main() {
  for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
    final themeName = themeMode == ThemeMode.light ? 'Light Mode' : 'Dark Mode';

    group('$themeName Error & Validation Semantics', () {
      // Menyiapkan dan membersihkan lingkungan setiap test
      void semanticTest(String name, Future<void> Function(WidgetTester) body) {
        testWidgets(name, (tester) async {
          final semanticsHandle = tester.ensureSemantics();

          try {
            await tester.binding.setSurfaceSize(_screenSize);

            await body(tester);

            expect(tester.takeException(), isNull);
          } finally {
            await tester.pumpWidget(const SizedBox.shrink());

            await tester.pump();

            semanticsHandle.dispose();

            await tester.binding.setSurfaceSize(null);
          }
        });
      }

      // Menguji judul seluruh variasi error
      semanticTest('ERR-01 Default error titles', (tester) async {
        expect(_errorTitles.length, AppErrorStateVariant.values.length);

        for (final entry in _errorTitles.entries) {
          await _pumpWidget(
            tester,
            themeMode: themeMode,
            child: AppErrorState(variant: entry.key),
          );

          _expectContent(tester, entry.value);

          debugPrint('${entry.key}: title PASS');
        }
      });

      // Menguji deskripsi seluruh variasi error
      semanticTest('ERR-02 Default error descriptions', (tester) async {
        expect(_errorDescriptions.length, AppErrorStateVariant.values.length);

        for (final entry in _errorDescriptions.entries) {
          await _pumpWidget(
            tester,
            themeMode: themeMode,
            child: AppErrorState(variant: entry.key),
          );

          _expectContent(tester, entry.value);

          debugPrint('${entry.key}: description PASS');
        }
      });

      // Menguji role dan enabled state tombol retry
      semanticTest('ERR-03 Retry button semantics', (tester) async {
        for (final variant in AppErrorStateVariant.values) {
          await _pumpWidget(
            tester,
            themeMode: themeMode,
            child: AppErrorState(variant: variant, onRetry: () {}),
          );

          final label = variant == AppErrorStateVariant.unauthorized
              ? 'Masuk Kembali'
              : 'Coba Lagi';

          final node = _buttonNode(tester, label);
          final data = node.getSemanticsData();

          expect(data.flagsCollection.isButton, isTrue);

          expect(data.flagsCollection.isEnabled.toBoolOrNull(), isTrue);

          expect(data.hasAction(SemanticsAction.tap), isTrue);

          _printNode(node);
        }
      });

      // Memastikan semantic tap menjalankan callback
      semanticTest('ERR-04 Retry semantic callback', (tester) async {
        var callbackCount = 0;

        await _pumpWidget(
          tester,
          themeMode: themeMode,
          child: AppErrorState(
            variant: AppErrorStateVariant.network,
            onRetry: () {
              callbackCount++;
            },
          ),
        );

        for (var index = 1; index <= 3; index++) {
          await _semanticTap(tester, 'Coba Lagi');

          expect(callbackCount, index);
        }

        // Memastikan tombol hilang tanpa callback
        await _pumpWidget(
          tester,
          themeMode: themeMode,
          child: const AppErrorState(variant: AppErrorStateVariant.network),
        );

        _expectNoContent(tester, 'Coba Lagi');

        debugPrint('Retry callbacks: 3/3 PASS');
      });

      // Memastikan pesan validasi dapat diakses
      semanticTest('ERR-05 Validation error content', (tester) async {
        final key = GlobalKey<FormState>();

        await _pumpWidget(
          tester,
          themeMode: themeMode,
          child: _buildValidationForm(key),
        );

        await _validate(tester, key, expected: false);

        expect(find.text(_fieldError), findsOneWidget);

        _expectContent(tester, _fieldError);
      });

      // Memeriksa status semantic input tidak valid
      semanticTest('ERR-06 Invalid field validation result', (tester) async {
        final key = GlobalKey<FormState>();

        await _pumpWidget(
          tester,
          themeMode: themeMode,
          child: _buildValidationForm(key),
        );

        await _validate(tester, key, expected: false);

        _expectValidation(
          tester,
          _fieldLabel,
          SemanticsValidationResult.invalid,
        );
      });

      // Memeriksa status semantic input valid
      semanticTest('ERR-07 Valid field validation result', (tester) async {
        final key = GlobalKey<FormState>();

        await _pumpWidget(
          tester,
          themeMode: themeMode,
          child: _buildValidationForm(key),
        );

        await _enterField(tester, 0, 'Samshi Yudha');

        await _validate(tester, key, expected: true);

        _expectValidation(tester, _fieldLabel, SemanticsValidationResult.valid);

        _expectNoContent(tester, _fieldError);
      });

      // Menguji errorText yang diberikan langsung
      semanticTest('ERR-08 Explicit error text', (tester) async {
        const message = 'Email sudah digunakan';

        await _pumpWidget(
          tester,
          themeMode: themeMode,
          child: const AppTextField(
            label: 'Email Driver',
            hint: 'Masukkan email',
            errorText: message,
          ),
        );

        await _finishAnimation(tester);

        expect(find.text(message), findsOneWidget);

        _expectContent(tester, message);

        final node = _fieldNode(tester, 'Email Driver');

        _printNode(node);
      });

      // Memastikan error tidak bocor ke input lain
      semanticTest('ERR-09 Error isolation between fields', (tester) async {
        final key = GlobalKey<FormState>();

        await _pumpWidget(
          tester,
          themeMode: themeMode,
          child: _buildValidationForm(key, twoFields: true),
        );

        await _validate(tester, key, expected: false);

        _expectContent(tester, _fieldError);

        _expectValidation(
          tester,
          _fieldLabel,
          SemanticsValidationResult.invalid,
        );

        final emailNode = _fieldNode(tester, 'Email Driver');

        _printNode(emailNode);

        expect(
          _nodeText(emailNode),
          isNot(contains(_normalize(_fieldError))),
          reason:
              'Error nama tidak boleh mencemari '
              'semantic input email.',
        );

        expect(
          emailNode.getSemanticsData().validationResult,
          isNot(SemanticsValidationResult.invalid),
        );

        debugPrint('Error isolation: PASS');
      });

      // Memeriksa duplikasi label standalone
      semanticTest('ERR-10 Duplicate error label prevention', (tester) async {
        final key = GlobalKey<FormState>();

        await _pumpWidget(
          tester,
          themeMode: themeMode,
          child: _buildValidationForm(key),
        );

        await _validate(tester, key, expected: false);

        _expectContent(tester, _fieldError);

        final pattern = RegExp(RegExp.escape(_normalize(_fieldError)));

        var standaloneCount = 0;

        for (final node in _pageNodes(tester)) {
          final data = node.getSemanticsData();

          // Hint field dan pesan error boleh terhubung
          // tanpa dianggap duplikasi label standalone.
          if (data.flagsCollection.isTextField) {
            continue;
          }

          final count = pattern.allMatches(_normalize(data.label)).length;

          standaloneCount += count;

          if (count > 0) {
            _printNode(node);
          }
        }

        debugPrint(
          'Standalone error label count: '
          '$standaloneCount',
        );

        expect(
          standaloneCount,
          lessThanOrEqualTo(1),
          reason:
              'Pesan error standalone tidak boleh '
              'terduplikasi.',
        );
      });

      // Menguji perubahan invalid menjadi valid
      semanticTest('ERR-11 Dynamic validation transition', (tester) async {
        final key = GlobalKey<FormState>();

        await _pumpWidget(
          tester,
          themeMode: themeMode,
          child: _buildValidationForm(key),
        );

        await _validate(tester, key, expected: false);

        _expectValidation(
          tester,
          _fieldLabel,
          SemanticsValidationResult.invalid,
        );

        await _enterField(tester, 0, 'Samshi');

        await _validate(tester, key, expected: true);

        _expectValidation(tester, _fieldLabel, SemanticsValidationResult.valid);

        await _enterField(tester, 0, '');

        await _validate(tester, key, expected: false);

        _expectValidation(
          tester,
          _fieldLabel,
          SemanticsValidationResult.invalid,
        );

        debugPrint('Invalid → Valid → Invalid: PASS');
      });

      // Memastikan pesan error lama tidak tertinggal
      semanticTest('ERR-12 Stale error exclusion', (tester) async {
        final key = GlobalKey<FormState>();

        await _pumpWidget(
          tester,
          themeMode: themeMode,
          child: _buildValidationForm(key),
        );

        await _validate(tester, key, expected: false);

        _expectContent(tester, _fieldError);

        await _enterField(tester, 0, 'Sa');

        await _validate(tester, key, expected: false);

        _expectContent(tester, 'Nama minimal 3 karakter');

        _expectNoContent(tester, _fieldError);

        await _enterField(tester, 0, 'Samshi Yudha');

        await _validate(tester, key, expected: true);

        _expectNoContent(tester, _fieldError);

        _expectNoContent(tester, 'Nama minimal 3 karakter');

        debugPrint('Stale error exclusion: PASS');
      });

      // Memeriksa live region status form
      semanticTest('ERR-13 Invalid form status live region', (tester) async {
        await _pumpWidget(
          tester,
          themeMode: themeMode,
          child: const InteractiveFormPreview(),
        );

        await _semanticTap(tester, 'Validasi Form');

        await _finishAnimation(tester);

        const message = 'Status: Form tidak valid';

        await _expectVisibleContent(tester, message);

        _expectLiveRegion(tester, message);
      });

      // Menguji pemulihan semantic setelah retry
      semanticTest('ERR-14 Retry semantic recovery', (tester) async {
        await _pumpWidget(
          tester,
          themeMode: themeMode,
          child: const InteractiveRetryPreview(),
        );

        _expectContent(tester, 'Koneksi bermasalah');

        await _semanticTap(tester, 'Coba Lagi');

        await tester.pump(const Duration(milliseconds: 100));

        final staleActions = _findNodes(tester, 'Coba Lagi').where(
          (node) => node.getSemanticsData().hasAction(SemanticsAction.tap),
        );

        expect(staleActions, isEmpty);

        await _finishAnimation(tester);

        _expectContent(tester, 'Menghubungkan kembali...');

        _expectNoContent(tester, 'Koneksi bermasalah');

        // Menunggu simulasi koneksi selesai
        await tester.pump(const Duration(seconds: 3));

        await _finishAnimation(tester);

        await _expectVisibleContent(tester, 'Koneksi berhasil');

        _expectNoContent(tester, 'Menghubungkan kembali...');

        await _semanticTap(tester, 'Simulasi Error Kembali');

        await _finishAnimation(tester);

        await _expectVisibleContent(tester, 'Koneksi bermasalah');

        debugPrint('Retry semantic recovery: PASS');
      });

      // Memeriksa error seluruh input wajib
      semanticTest('ERR-15 Interactive form validation', (tester) async {
        await _pumpWidget(
          tester,
          themeMode: themeMode,
          child: const InteractiveFormPreview(),
        );

        await _semanticTap(tester, 'Validasi Form');

        await _finishAnimation(tester);

        const errors = [
          'Nama wajib diisi',
          'Email wajib diisi',
          'Password wajib diisi',
          'Nominal wajib diisi',
        ];

        for (final error in errors) {
          await _expectVisibleContent(tester, error);
        }

        await _expectVisibleContent(tester, 'Status: Form tidak valid');

        debugPrint('Required field errors: 4/4 PASS');
      });

      // Memeriksa koreksi input dan reset form
      semanticTest('ERR-16 Form correction and reset recovery', (tester) async {
        await _pumpWidget(
          tester,
          themeMode: themeMode,
          child: const InteractiveFormPreview(),
        );

        await _semanticTap(tester, 'Validasi Form');

        await _finishAnimation(tester);

        await _enterField(tester, 0, 'Samshi Yudha');

        await _enterField(tester, 1, 'driver@example.com');

        await _enterField(tester, 2, 'RideonTest123');

        await _enterField(tester, 3, '150000');

        await _enterField(tester, 4, 'Pendapatan order');

        await _semanticTap(tester, 'Validasi Form');

        await _finishAnimation(tester);

        await _expectVisibleContent(tester, 'Status: Form valid');

        // Memeriksa semua input setelah koreksi
        for (var index = 0; index < 4; index++) {
          final field = find.byType(EditableText).at(index);

          await tester.ensureVisible(field);
          await _finishAnimation(tester);

          const labels = [
            'Nama Lengkap',
            'Email',
            'Password',
            'Nominal Pendapatan',
          ];

          _expectValidation(
            tester,
            labels[index],
            SemanticsValidationResult.valid,
          );
        }

        const errors = [
          'Nama wajib diisi',
          'Email wajib diisi',
          'Password wajib diisi',
          'Nominal wajib diisi',
        ];

        for (final error in errors) {
          expect(find.text(error), findsNothing);
          _expectNoContent(tester, error);
        }

        await _semanticTap(tester, 'Reset Form');

        await _finishAnimation(tester);

        await _expectVisibleContent(tester, 'Status: Belum divalidasi');

        _expectNoContent(tester, 'Status: Form valid');

        // Memastikan nilai input telah dikosongkan
        final fields = tester.widgetList<EditableText>(
          find.byType(EditableText),
        );

        for (final field in fields) {
          expect(field.controller.text, isEmpty);
        }

        debugPrint('Form correction: PASS');
        debugPrint('Form reset recovery: PASS');
      });
    });
  }
}
