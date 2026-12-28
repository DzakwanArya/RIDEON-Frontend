import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rideon/core/theme/app_theme.dart';
import 'package:rideon/dev/design_system/widgets/card_detail_preview.dart';
import 'package:rideon/dev/design_system/widgets/interactive_form_preview.dart';
import 'package:rideon/shared/widgets/app_button.dart';
import 'package:rideon/shared/widgets/app_card.dart';
import 'package:rideon/shared/widgets/app_loading.dart';
import 'package:rideon/shared/widgets/app_text_field.dart';
import 'package:rideon/shared/widgets/bento_card.dart';

const _screenSize = Size(430, 1200);

const _firstKey = ValueKey('first-button');
const _secondKey = ValueKey('second-button');
const _thirdKey = ValueKey('third-button');

const _disabledKey = ValueKey('disabled-button');
const _loadingKey = ValueKey('loading-button');

const _interactiveCardKey = ValueKey('interactive-card');
const _staticCardKey = ValueKey('static-card');

const _interactiveBentoKey = ValueKey('interactive-bento');
const _staticBentoKey = ValueKey('static-bento');

const _detailButtonKey = ValueKey('detail-button');

const _backgroundSaveKey = ValueKey('background-save');
const _backgroundResetKey = ValueKey('background-reset');

const _backgroundSaveLabel = 'Simpan Pendapatan';
const _backgroundResetLabel = 'Reset Pendapatan';
const _loadingMessage = 'Menyimpan pendapatan...';

// Menyelesaikan animasi dengan durasi terbatas
Future<void> _finishAnimation(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump();
}

// Menampilkan widget menggunakan tema RIDEON
Future<void> _pumpPage(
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
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox.expand(child: child),
          ),
        ),
      ),
    ),
  );

  await _finishAnimation(tester);

  final context = tester.element(find.byType(Scaffold).first);

  expect(
    Theme.of(context).brightness,
    themeMode == ThemeMode.dark ? Brightness.dark : Brightness.light,
  );
}

// Mengirim tombol Tab untuk fokus berikutnya
Future<void> _pressTab(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);

  await _finishAnimation(tester);
}

// Mengirim Shift + Tab untuk fokus sebelumnya
Future<void> _pressShiftTab(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);

  try {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  } finally {
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  }

  await _finishAnimation(tester);
}

// Mengaktifkan komponen melalui tombol Enter
Future<void> _pressEnter(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.enter);

  await _finishAnimation(tester);
}

// Mengaktifkan komponen melalui tombol Space
Future<void> _pressSpace(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.space);

  await _finishAnimation(tester);
}

// Memeriksa apakah fokus aktif berada di dalam widget
bool _hasFocusWithin(Finder finder) {
  final elements = finder.evaluate().toSet();

  if (elements.isEmpty) {
    return false;
  }

  final context = FocusManager.instance.primaryFocus?.context;

  if (context == null) {
    return false;
  }

  if (elements.contains(context)) {
    return true;
  }

  var found = false;

  context.visitAncestorElements((element) {
    if (elements.contains(element)) {
      found = true;
      return false;
    }

    return true;
  });

  return found;
}

// Memastikan widget menerima fokus keyboard
void _expectFocused(Finder finder, String label) {
  expect(finder, findsOneWidget);

  expect(
    _hasFocusWithin(finder),
    isTrue,
    reason: '$label harus menerima fokus.',
  );

  debugPrint('Focus: $label — PASS');
}

// Memastikan widget tidak menerima fokus
void _expectNotFocused(Finder finder, String label) {
  expect(finder, findsOneWidget);

  expect(
    _hasFocusWithin(finder),
    isFalse,
    reason: '$label tidak boleh menerima fokus.',
  );

  debugPrint('Focus exclusion: $label — PASS');
}

// Mencari komponen input berdasarkan label
Finder _fieldFinder(String label) {
  return find.byWidgetPredicate(
    (widget) => widget is AppTextField && widget.label == label,
  );
}

// Mengambil node input internal Flutter
EditableText _editableField(WidgetTester tester, String label) {
  return tester.widget<EditableText>(
    find.descendant(
      of: _fieldFinder(label),
      matching: find.byType(EditableText),
    ),
  );
}

// Memeriksa fokus input teks secara langsung
void _expectFieldFocused(WidgetTester tester, String label) {
  final editable = _editableField(tester, label);

  expect(
    editable.focusNode.hasPrimaryFocus,
    isTrue,
    reason: 'Input $label harus menerima fokus.',
  );

  debugPrint('Input focus: $label — PASS');
}

// Mengumpulkan semantic node secara rekursif
List<SemanticsNode> _collectNodes(SemanticsNode root) {
  final nodes = <SemanticsNode>[root];

  root.visitChildren((child) {
    nodes.addAll(_collectNodes(child));

    return true;
  });

  return nodes;
}

// Mengambil seluruh semantic node halaman
List<SemanticsNode> _pageNodes(WidgetTester tester) {
  var node = tester.getSemantics(find.byType(Scaffold).first);

  while (node.parent is SemanticsNode) {
    node = node.parent!;
  }

  return _collectNodes(node);
}

// Menggabungkan informasi semantic halaman
String _pageSemanticText(WidgetTester tester) {
  return _pageNodes(tester)
      .map((node) {
        final data = node.getSemanticsData();

        return '${data.label} ${data.value} ${data.hint}';
      })
      .join(' ');
}

// Memastikan semantic content tersedia
void _expectSemanticContent(WidgetTester tester, String content) {
  expect(
    _pageSemanticText(tester),
    contains(content),
    reason: 'Semantic content tidak ditemukan: $content',
  );

  debugPrint('Semantic content: $content — PASS');
}

// Memastikan semantic content tidak tersedia
void _expectSemanticExclusion(WidgetTester tester, String content) {
  expect(
    _pageSemanticText(tester),
    isNot(contains(content)),
    reason: 'Semantic content masih tersedia: $content',
  );

  debugPrint('Semantic exclusion: $content — PASS');
}

// Mengambil semantic node input
SemanticsNode _fieldSemanticNode(WidgetTester tester, String label) {
  final nodes = _pageNodes(tester).where((node) {
    final data = node.getSemanticsData();

    return data.flagsCollection.isTextField && data.label.contains(label);
  }).toList();

  expect(nodes, hasLength(1), reason: 'Semantic node input harus unik: $label');

  return nodes.single;
}

// Menampilkan tiga tombol untuk pengujian traversal
Widget _buildButtonGroup({
  VoidCallback? onFirst,
  VoidCallback? onSecond,
  VoidCallback? onThird,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppButton(
        key: _firstKey,
        label: 'Tombol Pertama',
        onPressed: onFirst ?? () {},
      ),

      const SizedBox(height: 16),

      AppButton(
        key: _secondKey,
        label: 'Tombol Kedua',
        variant: AppButtonVariant.outlined,
        onPressed: onSecond ?? () {},
      ),

      const SizedBox(height: 16),

      AppButton(
        key: _thirdKey,
        label: 'Tombol Ketiga',
        variant: AppButtonVariant.text,
        onPressed: onThird ?? () {},
      ),
    ],
  );
}

// Menampilkan komponen form yang sebenarnya
Widget _buildForm() {
  return const SingleChildScrollView(child: InteractiveFormPreview());
}

// Menampilkan kartu pembuka modal detail
Widget _buildModalPage() {
  return Builder(
    builder: (context) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppButton(
            key: _firstKey,
            label: 'Tombol Background',
            onPressed: () {},
          ),

          const SizedBox(height: 20),

          AppCard(
            key: _detailButtonKey,
            onTap: () {
              CardDetailPreview.show(
                context,
                title: 'Detail Kendaraan',
                value: 'Honda Beat',
                subtitle: 'Kendaraan utama driver',
                icon: Icons.two_wheeler_rounded,
                accentColor: Theme.of(context).colorScheme.primary,
                items: const [
                  CardDetailItem(
                    label: 'Jenis kendaraan',
                    value: 'Motor Matic',
                  ),
                  CardDetailItem(label: 'Tahun kendaraan', value: '2023'),
                ],
              );
            },
            child: const Text('Buka Detail Kendaraan'),
          ),

          const SizedBox(height: 20),

          AppButton(
            key: _thirdKey,
            label: 'Tombol Background Kedua',
            onPressed: () {},
          ),
        ],
      );
    },
  );
}

// Membuka modal melalui keyboard
Future<void> _openModal(WidgetTester tester) async {
  await _pressTab(tester);

  _expectFocused(find.byKey(_firstKey), 'Tombol Background');

  await _pressTab(tester);

  _expectFocused(find.byKey(_detailButtonKey), 'Kartu detail kendaraan');

  await _pressEnter(tester);
  await tester.pumpAndSettle();

  expect(find.byType(CardDetailPreview), findsOneWidget);

  debugPrint('Keyboard modal activation: PASS');
}

// Mencari tombol penutup modal
Finder _closeButton() {
  return find.descendant(
    of: find.byType(CardDetailPreview),
    matching: find.widgetWithText(AppButton, 'Tutup'),
  );
}

// Memeriksa fokus pada scope modal
void _expectModalScope(WidgetTester tester) {
  final context = tester.element(find.byType(CardDetailPreview));

  final scope = FocusScope.of(context);

  expect(scope.hasFocus, isTrue, reason: 'Focus scope modal harus aktif.');

  _expectNotFocused(find.byKey(_firstKey), 'Tombol background pertama');

  _expectNotFocused(find.byKey(_detailButtonKey), 'Kartu pembuka modal');

  _expectNotFocused(find.byKey(_thirdKey), 'Tombol background kedua');

  debugPrint('Modal focus scope: PASS');
}

// Mencapai tombol tutup melalui traversal keyboard
Future<void> _focusCloseButton(WidgetTester tester) async {
  final closeButton = _closeButton();

  for (var index = 0; index < 6; index++) {
    if (_hasFocusWithin(closeButton)) {
      break;
    }

    await _pressTab(tester);
  }

  _expectFocused(closeButton, 'Tutup modal');
}

// Menutup modal melalui keyboard
Future<void> _closeModal(WidgetTester tester) async {
  await _focusCloseButton(tester);

  await _pressEnter(tester);
  await tester.pumpAndSettle();

  expect(find.byType(CardDetailPreview), findsNothing);

  debugPrint('Keyboard modal dismissal: PASS');
}

// Harness untuk mengontrol status loading overlay
class _OverlayHarness extends StatefulWidget {
  final VoidCallback onSave;
  final VoidCallback onReset;

  const _OverlayHarness({
    super.key,
    required this.onSave,
    required this.onReset,
  });

  @override
  State<_OverlayHarness> createState() => _OverlayHarnessState();
}

class _OverlayHarnessState extends State<_OverlayHarness> {
  bool _isLoading = false;

  // Mengubah status loading secara langsung
  void setLoading(bool value) {
    setState(() {
      _isLoading = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppLoadingOverlay(
      isLoading: _isLoading,
      message: _loadingMessage,
      subtitle: 'Mohon tunggu sebentar',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Ringkasan pendapatan driver'),

          const SizedBox(height: 20),

          AppButton(
            key: _backgroundSaveKey,
            label: _backgroundSaveLabel,
            onPressed: widget.onSave,
          ),

          const SizedBox(height: 16),

          AppButton(
            key: _backgroundResetKey,
            label: _backgroundResetLabel,
            variant: AppButtonVariant.outlined,
            onPressed: widget.onReset,
          ),
        ],
      ),
    );
  }
}

// Mencari barrier khusus milik loading overlay
Finder _findLoadingBarrier() {
  final overlay = find.byType(AppLoadingOverlay);

  expect(overlay, findsOneWidget);

  return find.descendant(of: overlay, matching: find.byType(ModalBarrier));
}

// Memastikan background overlay tidak menerima fokus
void _expectOverlayIsolation(WidgetTester tester) {
  expect(_findLoadingBarrier(), findsOneWidget);

  _expectNotFocused(find.byKey(_backgroundSaveKey), _backgroundSaveLabel);

  _expectNotFocused(find.byKey(_backgroundResetKey), _backgroundResetLabel);

  _expectSemanticExclusion(tester, _backgroundSaveLabel);

  _expectSemanticExclusion(tester, _backgroundResetLabel);

  _expectSemanticContent(tester, _loadingMessage);

  debugPrint('Overlay focus isolation: PASS');
}

// Memastikan background kembali tersedia
void _expectOverlayRecovery(WidgetTester tester) {
  _expectSemanticContent(tester, _backgroundSaveLabel);

  _expectSemanticContent(tester, _backgroundResetLabel);

  _expectSemanticExclusion(tester, _loadingMessage);

  // Mengabaikan barrier route yang bukan bagian loading overlay
  final overlayBarrier = _findLoadingBarrier();

  expect(overlayBarrier, findsNothing);

  debugPrint('Loading overlay barrier removed: PASS');

  debugPrint('Overlay semantic recovery: PASS');
}

void main() {
  for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
    final themeName = themeMode == ThemeMode.light ? 'Light Mode' : 'Dark Mode';

    group('SEM-08 Focus Order & Overlay $themeName', () {
      // Menyiapkan layar dan resource untuk setiap pengujian
      void focusTest(
        String description,
        Future<void> Function(WidgetTester tester) body,
      ) {
        testWidgets(description, (tester) async {
          await tester.binding.setSurfaceSize(_screenSize);

          final semanticsHandle = tester.ensureSemantics();

          try {
            await body(tester);

            expect(tester.takeException(), isNull);

            debugPrint('$themeName $description: PASS');
          } finally {
            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pump();

            semanticsHandle.dispose();

            await tester.binding.setSurfaceSize(null);
          }
        });
      }

      focusTest('FOC-01 Initial focus state', (tester) async {
        await _pumpPage(
          tester,
          themeMode: themeMode,
          child: _buildButtonGroup(),
        );

        // Memastikan tidak ada tombol aktif secara otomatis
        _expectNotFocused(find.byKey(_firstKey), 'Tombol Pertama');

        _expectNotFocused(find.byKey(_secondKey), 'Tombol Kedua');

        _expectNotFocused(find.byKey(_thirdKey), 'Tombol Ketiga');

        await _pressTab(tester);

        _expectFocused(find.byKey(_firstKey), 'Tombol Pertama');

        debugPrint('Initial keyboard focus: PASS');
      });

      focusTest('FOC-02 Forward keyboard traversal', (tester) async {
        await _pumpPage(
          tester,
          themeMode: themeMode,
          child: _buildButtonGroup(),
        );

        final keys = [_firstKey, _secondKey, _thirdKey];

        final labels = ['Tombol Pertama', 'Tombol Kedua', 'Tombol Ketiga'];

        // Menguji perpindahan fokus maju
        for (var index = 0; index < keys.length; index++) {
          await _pressTab(tester);

          _expectFocused(find.byKey(keys[index]), labels[index]);
        }

        debugPrint('Forward focus traversal: 3/3 PASS');
      });

      focusTest('FOC-03 Reverse keyboard traversal', (tester) async {
        await _pumpPage(
          tester,
          themeMode: themeMode,
          child: _buildButtonGroup(),
        );

        for (var index = 0; index < 3; index++) {
          await _pressTab(tester);
        }

        _expectFocused(find.byKey(_thirdKey), 'Tombol Ketiga');

        // Menguji perpindahan fokus mundur
        await _pressShiftTab(tester);

        _expectFocused(find.byKey(_secondKey), 'Tombol Kedua');

        await _pressShiftTab(tester);

        _expectFocused(find.byKey(_firstKey), 'Tombol Pertama');

        debugPrint('Reverse focus traversal: PASS');
      });

      focusTest('FOC-04 Disabled widget focus exclusion', (tester) async {
        var blockedCallbacks = 0;
        var activeCallbacks = 0;

        await _pumpPage(
          tester,
          themeMode: themeMode,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppButton(
                key: _firstKey,
                label: 'Tombol Aktif Pertama',
                onPressed: () {
                  activeCallbacks++;
                },
              ),

              const SizedBox(height: 16),

              AppButton(
                key: _disabledKey,
                label: 'Tombol Disabled',
                isDisabled: true,
                onPressed: () {
                  blockedCallbacks++;
                },
              ),

              const SizedBox(height: 16),

              AppButton(
                key: _loadingKey,
                label: 'Tombol Loading',
                isLoading: true,
                onPressed: () {
                  blockedCallbacks++;
                },
              ),

              const SizedBox(height: 16),

              AppButton(
                key: _thirdKey,
                label: 'Tombol Aktif Terakhir',
                onPressed: () {
                  activeCallbacks++;
                },
              ),
            ],
          ),
        );

        await _pressTab(tester);

        _expectFocused(find.byKey(_firstKey), 'Tombol Aktif Pertama');

        // Disabled dan loading harus dilewati
        await _pressTab(tester);

        _expectFocused(find.byKey(_thirdKey), 'Tombol Aktif Terakhir');

        _expectNotFocused(find.byKey(_disabledKey), 'Tombol Disabled');

        _expectNotFocused(find.byKey(_loadingKey), 'Tombol Loading');

        await _pressEnter(tester);

        expect(activeCallbacks, 1);
        expect(blockedCallbacks, 0);

        await _pressShiftTab(tester);

        _expectFocused(find.byKey(_firstKey), 'Tombol Aktif Pertama');

        debugPrint('Disabled and loading focus exclusion: PASS');
      });

      focusTest('FOC-05 Interactive form focus traversal', (tester) async {
        await _pumpPage(tester, themeMode: themeMode, child: _buildForm());

        // Memeriksa urutan input utama
        await _pressTab(tester);
        _expectFieldFocused(tester, 'Nama Lengkap');

        await _pressTab(tester);
        _expectFieldFocused(tester, 'Email');

        await _pressTab(tester);
        _expectFieldFocused(tester, 'Password');

        // Tombol visibilitas password harus dapat dijangkau
        await _pressTab(tester);

        final visibilityButton = find.descendant(
          of: _fieldFinder('Password'),
          matching: find.byType(IconButton),
        );

        _expectFocused(visibilityButton, 'Visibilitas Password');

        await _pressTab(tester);
        _expectFieldFocused(tester, 'Nominal Pendapatan');

        await _pressTab(tester);
        _expectFieldFocused(tester, 'Catatan');

        await _pressTab(tester);

        _expectFocused(
          find.widgetWithText(AppButton, 'Validasi Form'),
          'Validasi Form',
        );

        await _pressTab(tester);

        _expectFocused(
          find.widgetWithText(AppButton, 'Reset Form'),
          'Reset Form',
        );

        debugPrint('Form keyboard traversal: 8/8 PASS');
      });

      focusTest('FOC-06 Password visibility keyboard focus', (tester) async {
        await _pumpPage(
          tester,
          themeMode: themeMode,
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(label: 'Password Driver', isPassword: true),
            ],
          ),
        );

        await _pressTab(tester);

        _expectFieldFocused(tester, 'Password Driver');

        expect(_editableField(tester, 'Password Driver').obscureText, isTrue);

        await _pressTab(tester);

        final visibilityButton = find.descendant(
          of: _fieldFinder('Password Driver'),
          matching: find.byType(IconButton),
        );

        _expectFocused(visibilityButton, 'Tombol Visibilitas Password');

        // Menampilkan password melalui keyboard
        await _pressEnter(tester);

        expect(_editableField(tester, 'Password Driver').obscureText, isFalse);

        _expectFocused(visibilityButton, 'Tombol Visibilitas Password');

        // Menyembunyikan kembali password
        await _pressEnter(tester);

        expect(_editableField(tester, 'Password Driver').obscureText, isTrue);

        debugPrint('Password keyboard toggle: 2/2 PASS');
      });

      focusTest('FOC-07 Text field semantic focus action', (tester) async {
        await _pumpPage(
          tester,
          themeMode: themeMode,
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(label: 'Nama Driver', hint: 'Masukkan nama driver'),

              SizedBox(height: 20),

              AppTextField(
                label: 'Email Driver',
                hint: 'Masukkan email driver',
              ),
            ],
          ),
        );

        // Menjalankan semantic focus tanpa touch gesture
        for (final label in ['Nama Driver', 'Email Driver']) {
          final node = _fieldSemanticNode(tester, label);
          final data = node.getSemanticsData();

          expect(data.hasAction(SemanticsAction.focus), isTrue);

          final owner = node.owner;

          expect(owner, isNotNull);

          owner!.performAction(node.id, SemanticsAction.focus);

          await _finishAnimation(tester);

          _expectFieldFocused(tester, label);

          debugPrint('Semantic focus action $label: PASS');
        }

        expect(
          _editableField(tester, 'Nama Driver').focusNode.hasPrimaryFocus,
          isFalse,
        );

        debugPrint('Semantic focus transfer: PASS');
      });

      focusTest('FOC-08 Button keyboard activation', (tester) async {
        final callbacks = <AppButtonVariant, int>{
          for (final variant in AppButtonVariant.values) variant: 0,
        };

        await _pumpPage(
          tester,
          themeMode: themeMode,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final variant in AppButtonVariant.values) ...[
                AppButton(
                  key: ValueKey(variant),
                  label: 'Tombol ${variant.name}',
                  variant: variant,
                  onPressed: () {
                    callbacks[variant] = callbacks[variant]! + 1;
                  },
                ),

                const SizedBox(height: 12),
              ],
            ],
          ),
        );

        // Memeriksa semua variasi tombol
        for (final variant in AppButtonVariant.values) {
          await _pressTab(tester);

          _expectFocused(find.byKey(ValueKey(variant)), variant.name);

          await _pressEnter(tester);

          expect(callbacks[variant], 1);

          await _pressSpace(tester);

          expect(callbacks[variant], 2);

          debugPrint('${variant.name} Enter & Space: 2/2 PASS');
        }

        expect(callbacks.values.fold<int>(0, (sum, count) => sum + count), 10);

        debugPrint('Keyboard button callbacks: 10/10 PASS');
      });

      focusTest('FOC-09 AppCard keyboard focus behavior', (tester) async {
        var callbacks = 0;

        await _pumpPage(
          tester,
          themeMode: themeMode,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                key: _interactiveCardKey,
                onTap: () {
                  callbacks++;
                },
                child: const Text('Kartu Interaktif'),
              ),

              const SizedBox(height: 20),

              const AppCard(
                key: _staticCardKey,
                child: Text('Kartu Noninteraktif'),
              ),

              const SizedBox(height: 20),

              AppButton(
                key: _thirdKey,
                label: 'Tombol Berikutnya',
                onPressed: () {},
              ),
            ],
          ),
        );

        await _pressTab(tester);

        _expectFocused(find.byKey(_interactiveCardKey), 'AppCard interaktif');

        await _pressEnter(tester);

        expect(callbacks, 1);

        await _pressSpace(tester);

        expect(callbacks, 2);

        // Kartu noninteraktif harus dilewati
        await _pressTab(tester);

        _expectFocused(find.byKey(_thirdKey), 'Tombol Berikutnya');

        _expectNotFocused(find.byKey(_staticCardKey), 'AppCard noninteraktif');

        debugPrint('AppCard keyboard activation: 2/2 PASS');
      });

      focusTest('FOC-10 BentoCard keyboard focus behavior', (tester) async {
        var callbacks = 0;

        await _pumpPage(
          tester,
          themeMode: themeMode,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BentoCard(
                key: _interactiveBentoKey,
                title: 'Pendapatan Interaktif',
                value: 'Rp150.000',
                icon: Icons.wallet_outlined,
                onTap: () {
                  callbacks++;
                },
              ),

              const SizedBox(height: 20),

              const BentoCard(
                key: _staticBentoKey,
                title: 'Pendapatan Noninteraktif',
                value: 'Rp165.000',
                icon: Icons.wallet_outlined,
              ),

              const SizedBox(height: 20),

              AppButton(
                key: _thirdKey,
                label: 'Tombol Berikutnya',
                onPressed: () {},
              ),
            ],
          ),
        );

        await _pressTab(tester);

        _expectFocused(
          find.byKey(_interactiveBentoKey),
          'BentoCard interaktif',
        );

        await _pressEnter(tester);

        expect(callbacks, 1);

        await _pressSpace(tester);

        expect(callbacks, 2);

        // Memastikan tidak ada focus stop tambahan pada kartu
        await _pressTab(tester);

        _expectFocused(find.byKey(_thirdKey), 'Tombol Berikutnya');

        _expectNotFocused(
          find.byKey(_staticBentoKey),
          'BentoCard noninteraktif',
        );

        debugPrint('BentoCard keyboard activation: 2/2 PASS');
        debugPrint('BentoCard single focus stop: PASS');
      });

      focusTest('FOC-11 Modal initial focus scope', (tester) async {
        await _pumpPage(tester, themeMode: themeMode, child: _buildModalPage());

        await _openModal(tester);

        _expectModalScope(tester);

        await _focusCloseButton(tester);

        debugPrint('Modal initial focus and close access: PASS');

        await _closeModal(tester);
      });

      focusTest('FOC-12 Modal background focus isolation', (tester) async {
        await _pumpPage(tester, themeMode: themeMode, child: _buildModalPage());

        await _openModal(tester);

        await _focusCloseButton(tester);

        // Memastikan traversal tetap berada dalam modal
        for (var index = 0; index < 3; index++) {
          await _pressTab(tester);

          _expectModalScope(tester);

          debugPrint('Modal forward isolation ${index + 1}/3: PASS');
        }

        for (var index = 0; index < 3; index++) {
          await _pressShiftTab(tester);

          _expectModalScope(tester);

          debugPrint('Modal reverse isolation ${index + 1}/3: PASS');
        }

        await _closeModal(tester);

        debugPrint('Modal traversal isolation: 6/6 PASS');
      });

      focusTest('FOC-13 Modal focus recovery', (tester) async {
        await _pumpPage(tester, themeMode: themeMode, child: _buildModalPage());

        await _openModal(tester);
        await _closeModal(tester);

        // Fokus harus kembali ke komponen pembuka modal
        _expectFocused(find.byKey(_detailButtonKey), 'Kartu pembuka modal');

        await _pressTab(tester);

        _expectFocused(find.byKey(_thirdKey), 'Tombol Background Kedua');

        debugPrint('Modal focus restoration: PASS');
        debugPrint('Post-modal traversal recovery: PASS');
      });

      focusTest('FOC-14 Loading overlay focus isolation', (tester) async {
        final overlayKey = GlobalKey<_OverlayHarnessState>();

        var saveCallbacks = 0;
        var resetCallbacks = 0;

        await _pumpPage(
          tester,
          themeMode: themeMode,
          child: _OverlayHarness(
            key: overlayKey,
            onSave: () {
              saveCallbacks++;
            },
            onReset: () {
              resetCallbacks++;
            },
          ),
        );

        await _pressTab(tester);

        _expectFocused(find.byKey(_backgroundSaveKey), _backgroundSaveLabel);

        // Mengaktifkan overlay ketika background memiliki fokus
        overlayKey.currentState!.setLoading(true);

        await _finishAnimation(tester);

        _expectOverlayIsolation(tester);

        for (var index = 0; index < 3; index++) {
          await _pressTab(tester);

          _expectOverlayIsolation(tester);

          await _pressEnter(tester);
        }

        for (var index = 0; index < 3; index++) {
          await _pressShiftTab(tester);

          _expectOverlayIsolation(tester);

          await _pressSpace(tester);
        }

        expect(saveCallbacks, 0);
        expect(resetCallbacks, 0);

        debugPrint('Overlay keyboard callbacks: 0');
        debugPrint('Loading focus isolation: 6/6 PASS');

        overlayKey.currentState!.setLoading(false);

        await _finishAnimation(tester);
      });

      focusTest('FOC-15 Loading overlay focus recovery', (tester) async {
        final overlayKey = GlobalKey<_OverlayHarnessState>();

        var saveCallbacks = 0;
        var resetCallbacks = 0;

        await _pumpPage(
          tester,
          themeMode: themeMode,
          child: _OverlayHarness(
            key: overlayKey,
            onSave: () {
              saveCallbacks++;
            },
            onReset: () {
              resetCallbacks++;
            },
          ),
        );

        await _pressTab(tester);

        _expectFocused(find.byKey(_backgroundSaveKey), _backgroundSaveLabel);

        overlayKey.currentState!.setLoading(true);

        await _finishAnimation(tester);

        _expectOverlayIsolation(tester);

        // Memulihkan konten setelah loading selesai
        overlayKey.currentState!.setLoading(false);

        await _finishAnimation(tester);

        _expectOverlayRecovery(tester);

        // Memastikan fokus sebelumnya dipulihkan
        _expectFocused(find.byKey(_backgroundSaveKey), _backgroundSaveLabel);

        await _pressEnter(tester);

        expect(saveCallbacks, 1);

        await _pressTab(tester);

        _expectFocused(find.byKey(_backgroundResetKey), _backgroundResetLabel);

        await _pressEnter(tester);

        expect(resetCallbacks, 1);

        debugPrint('Previous focus restoration: PASS');
        debugPrint('Overlay keyboard recovery: 2/2 PASS');
      });

      focusTest('FOC-16 Repeated focus recovery lifecycle', (tester) async {
        final overlayKey = GlobalKey<_OverlayHarnessState>();

        var saveCallbacks = 0;
        var resetCallbacks = 0;

        await _pumpPage(
          tester,
          themeMode: themeMode,
          child: _OverlayHarness(
            key: overlayKey,
            onSave: () {
              saveCallbacks++;
            },
            onReset: () {
              resetCallbacks++;
            },
          ),
        );

        await _pressTab(tester);

        // Menguji pemulihan fokus berulang kali
        for (var cycle = 1; cycle <= 3; cycle++) {
          _expectFocused(find.byKey(_backgroundSaveKey), _backgroundSaveLabel);

          overlayKey.currentState!.setLoading(true);

          await _finishAnimation(tester);

          _expectOverlayIsolation(tester);

          await _pressEnter(tester);

          expect(saveCallbacks, cycle - 1);
          expect(resetCallbacks, 0);

          overlayKey.currentState!.setLoading(false);

          await _finishAnimation(tester);

          _expectOverlayRecovery(tester);

          _expectFocused(find.byKey(_backgroundSaveKey), _backgroundSaveLabel);

          await _pressEnter(tester);

          expect(saveCallbacks, cycle);

          // Memastikan traversal tetap tersedia setelah recovery
          await _pressTab(tester);

          _expectFocused(
            find.byKey(_backgroundResetKey),
            _backgroundResetLabel,
          );

          await _pressShiftTab(tester);

          _expectFocused(find.byKey(_backgroundSaveKey), _backgroundSaveLabel);

          debugPrint('Repeated focus recovery cycle $cycle/3: PASS');
        }

        expect(saveCallbacks, 3);
        expect(resetCallbacks, 0);

        debugPrint('Repeated focus recovery: 3/3 PASS');
        debugPrint('Duplicate keyboard callbacks prevented: PASS');
      });
    });
  }
}
