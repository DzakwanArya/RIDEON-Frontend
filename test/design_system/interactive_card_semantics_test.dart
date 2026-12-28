import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rideon/core/theme/app_theme.dart';
import 'package:rideon/shared/widgets/app_button.dart';
import 'package:rideon/shared/widgets/app_card.dart';
import 'package:rideon/shared/widgets/bento_card.dart';
import 'package:rideon/dev/design_system/widgets/card_detail_preview.dart';

import 'design_system_test_helper.dart';

const _screenSize = Size(430, 932);

const _appCardTitle = 'Kendaraan Driver';
const _appCardSubtitle = 'Honda Beat Motor Matic';

const _bentoTitle = 'Pendapatan Bersih';
const _bentoValue = 'Rp130.000';
const _bentoSubtitle = 'Hari ini';

// Model skenario kartu pada Design System Preview
class _CardScenario {
  final String id;
  final String name;
  final String? bentoTitle;
  final List<String> cardContent;
  final String detailTitle;
  final String detailValue;
  final String detailSubtitle;
  final Map<String, String> detailItems;

  const _CardScenario({
    required this.id,
    required this.name,
    this.bentoTitle,
    required this.cardContent,
    required this.detailTitle,
    required this.detailValue,
    required this.detailSubtitle,
    required this.detailItems,
  });
}

// Data pengujian berdasarkan implementasi Design System
const _cardScenarios = <_CardScenario>[
  _CardScenario(
    id: 'CRD-09',
    name: 'Honda Beat',
    cardContent: ['Honda Beat', 'Kendaraan utama', 'Lihat detail kendaraan'],
    detailTitle: 'Detail Kendaraan',
    detailValue: 'Honda Beat',
    detailSubtitle: 'Kendaraan utama',
    detailItems: {
      'Nama kendaraan': 'Honda Beat',
      'Jenis kendaraan': 'Motor Matic',
      'Tahun kendaraan': '2023',
      'Interval service': '3 Bulan',
      'Status kendaraan': 'Aktif',
    },
  ),
  _CardScenario(
    id: 'CRD-10',
    name: 'Pendapatan Bersih',
    bentoTitle: 'Pendapatan Bersih',
    cardContent: ['Pendapatan Bersih', 'Rp130.000', 'Hari ini'],
    detailTitle: 'Pendapatan Bersih',
    detailValue: 'Rp130.000',
    detailSubtitle: 'Ringkasan keuangan hari ini',
    detailItems: {
      'Pendapatan order': 'Rp150.000',
      'Tip customer': 'Rp15.000',
      'Total pendapatan': 'Rp165.000',
      'Pengeluaran': '-Rp35.000',
      'Pendapatan bersih': 'Rp130.000',
    },
  ),
  _CardScenario(
    id: 'CRD-11',
    name: 'Pendapatan',
    bentoTitle: 'Pendapatan',
    cardContent: ['Pendapatan', 'Rp150.000', 'Order hari ini'],
    detailTitle: 'Detail Pendapatan',
    detailValue: 'Rp150.000',
    detailSubtitle: 'Pendapatan order hari ini',
    detailItems: {
      'ShopeeFood': 'Rp100.000',
      'GoFood': 'Rp50.000',
      'Total pendapatan order': 'Rp150.000',
    },
  ),
  _CardScenario(
    id: 'CRD-12',
    name: 'Pengeluaran',
    bentoTitle: 'Pengeluaran',
    cardContent: ['Pengeluaran', 'Rp35.000', 'Operasional'],
    detailTitle: 'Detail Pengeluaran',
    detailValue: 'Rp35.000',
    detailSubtitle: 'Pengeluaran operasional hari ini',
    detailItems: {
      'Bensin': 'Rp25.000',
      'Parkir': 'Rp5.000',
      'Makan': 'Rp5.000',
      'Total pengeluaran': 'Rp35.000',
    },
  ),
  _CardScenario(
    id: 'CRD-13',
    name: 'Tip Customer',
    bentoTitle: 'Tip Customer',
    cardContent: ['Tip Customer', 'Rp15.000', 'Tip hari ini'],
    detailTitle: 'Detail Tip Customer',
    detailValue: 'Rp15.000',
    detailSubtitle: 'Tip customer hari ini',
    detailItems: {
      'Tip tunai': 'Rp10.000',
      'Tip digital': 'Rp5.000',
      'Total tip': 'Rp15.000',
    },
  ),
  _CardScenario(
    id: 'CRD-14',
    name: 'Service Motor',
    bentoTitle: 'Service Motor',
    cardContent: ['Service Motor', '7 Hari', 'Menuju jadwal service'],
    detailTitle: 'Service Reminder',
    detailValue: '7 Hari',
    detailSubtitle: 'Menuju jadwal service berikutnya',
    detailItems: {
      'Kendaraan': 'Honda Beat',
      'Service terakhir': '30 September 2026',
      'Interval service': '3 Bulan',
      'Service berikutnya': '30 Desember 2026',
      'Tanggal simulasi': '23 Desember 2026',
      'Sisa waktu': '7 Hari',
      'Status': 'Segera service',
    },
  ),
];

// Kartu kendaraan tambahan dengan modal yang sama
const _neutralVehicleScenario = _CardScenario(
  id: 'CRD-16',
  name: 'Kendaraan Utama',
  bentoTitle: 'Kendaraan Utama',
  cardContent: ['Kendaraan Utama', 'Honda Beat', 'Motor operasional'],
  detailTitle: 'Detail Kendaraan',
  detailValue: 'Honda Beat',
  detailSubtitle: 'Kendaraan utama',
  detailItems: {
    'Nama kendaraan': 'Honda Beat',
    'Jenis kendaraan': 'Motor Matic',
    'Tahun kendaraan': '2023',
    'Interval service': '3 Bulan',
    'Status kendaraan': 'Aktif',
  },
);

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

  for (int index = 0; index < 10; index++) {
    await tester.pump(const Duration(milliseconds: 100));
  }

  await tester.pump();
  await tester.pump();
}

// Menyiapkan reusable card pada tema pengujian
Future<void> _pumpCard(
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

  await _finishAnimation(tester);

  final expectedBrightness = themeMode == ThemeMode.dark
      ? Brightness.dark
      : Brightness.light;

  expect(
    Theme.of(tester.element(find.byType(Scaffold))).brightness,
    expectedBrightness,
  );
}

// Membuat AppCard untuk pengujian terisolasi
Widget _buildAppCard({VoidCallback? onTap}) {
  return AppCard(
    onTap: onTap,
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(_appCardTitle),
        SizedBox(height: 8),
        Text(_appCardSubtitle),
      ],
    ),
  );
}

// Membuat BentoCard untuk pengujian terisolasi
Widget _buildBentoCard({VoidCallback? onTap}) {
  return BentoCard(
    title: _bentoTitle,
    value: _bentoValue,
    subtitle: _bentoSubtitle,
    icon: Icons.account_balance_wallet_outlined,
    variant: BentoCardVariant.balance,
    onTap: onTap,
  );
}

// Menormalkan teks semantics untuk assertion
String _normalizeText(String value) {
  return value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}

// Mengambil seluruh node semantics dalam satu subtree
List<SemanticsNode> _collectNodes(SemanticsNode root) {
  final nodes = <SemanticsNode>[];

  void visit(SemanticsNode node) {
    nodes.add(node);

    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(root);

  return nodes;
}

// Mengambil node yang menyediakan aksi tap
List<SemanticsNode> _collectTapNodes(SemanticsNode root) {
  return _collectNodes(root).where((node) {
    return node.getSemanticsData().hasAction(SemanticsAction.tap);
  }).toList();
}

// Mencari InkWell dengan callback aktif
Finder _findActiveInkWell(Finder cardFinder) {
  return find.descendant(
    of: cardFinder,
    matching: find.byWidgetPredicate(
      (widget) => widget is InkWell && widget.onTap != null,
    ),
  );
}

// Mengambil node interaktif utama kartu
SemanticsNode _getInteractiveCardNode(WidgetTester tester, Finder cardFinder) {
  expect(cardFinder, findsOneWidget);

  final activeInkWell = _findActiveInkWell(cardFinder);

  expect(
    activeInkWell,
    findsOneWidget,
    reason: 'Kartu harus memiliki satu InkWell aktif.',
  );

  final root = tester.getSemantics(activeInkWell);
  final tapNodes = _collectTapNodes(root);

  expect(
    tapNodes,
    hasLength(1),
    reason: 'Kartu harus memiliki satu semantic tap action.',
  );

  return tapNodes.single;
}

// Memastikan role dan aksi kartu interaktif
void _expectInteractiveRole(SemanticsNode node) {
  final data = node.getSemanticsData();
  final flags = data.flagsCollection;

  expect(
    flags.isButton,
    isTrue,
    reason: 'Kartu interaktif harus memiliki button role.',
  );

  expect(
    data.hasAction(SemanticsAction.tap),
    isTrue,
    reason: 'Kartu interaktif harus menyediakan tap action.',
  );

  expect(
    flags.isEnabled.toBoolOrNull(),
    isNot(false),
    reason: 'Kartu interaktif tidak boleh berstatus disabled.',
  );
}

// Memastikan informasi tergabung pada node interaktif
void _expectCardContent(SemanticsNode node, List<String> expectedContent) {
  final data = node.getSemanticsData();

  final content = _normalizeText('${data.label} ${data.value} ${data.hint}');

  for (final expected in expectedContent) {
    expect(
      content,
      contains(_normalizeText(expected)),
      reason: 'Informasi "$expected" harus dapat diakses.',
    );
  }
}

// Memeriksa kartu tanpa callback
void _expectNoninteractiveCard(
  WidgetTester tester,
  Finder cardFinder,
  List<String> expectedContent,
) {
  expect(cardFinder, findsOneWidget);
  expect(_findActiveInkWell(cardFinder), findsNothing);

  final root = tester.getSemantics(cardFinder);
  final nodes = _collectNodes(root);

  expect(
    _collectTapNodes(root),
    isEmpty,
    reason: 'Kartu statis tidak boleh memiliki tap action.',
  );

  for (final node in nodes) {
    expect(
      node.getSemanticsData().flagsCollection.isButton,
      isFalse,
      reason: 'Kartu statis tidak boleh memiliki button role.',
    );
  }

  final content = _normalizeText(
    nodes
        .map((node) {
          final data = node.getSemanticsData();

          return '${data.label} ${data.value} ${data.hint}';
        })
        .join(' '),
  );

  for (final expected in expectedContent) {
    expect(
      content,
      contains(_normalizeText(expected)),
      reason: 'Konten kartu statis harus tetap dapat dibaca.',
    );
  }
}

// Menjalankan aksi melalui semantic tree
Future<void> _performSemanticTap(
  WidgetTester tester,
  SemanticsNode node,
) async {
  expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);

  final owner = node.owner;

  expect(owner, isNotNull);

  owner!.performAction(node.id, SemanticsAction.tap);

  await _finishAnimation(tester);
}

// Menampilkan informasi node untuk diagnosis
void _printCardSemantics(String name, SemanticsNode node) {
  final data = node.getSemanticsData();
  final flags = data.flagsCollection;

  debugPrint('========== $name ==========');
  debugPrint('Semantic node ID: ${node.id}');
  debugPrint('Label: ${data.label}');
  debugPrint('Value: ${data.value}');
  debugPrint('Hint: ${data.hint}');
  debugPrint('Button role: ${flags.isButton}');
  debugPrint('Enabled: ${flags.isEnabled.toBoolOrNull()}');
  debugPrint('Focused: ${flags.isFocused.toBoolOrNull()}');
  debugPrint('Tap action: ${data.hasAction(SemanticsAction.tap)}');
  debugPrint('Focus action: ${data.hasAction(SemanticsAction.focus)}');
  debugPrint('Node data: $data');
}

// Mencari kartu preview tanpa konflik teks Honda Beat
Finder _findPreviewCard(_CardScenario scenario) {
  if (scenario.bentoTitle != null) {
    return find.byWidgetPredicate(
      (widget) =>
          widget is BentoCard &&
          widget.title == scenario.bentoTitle &&
          widget.onTap != null,
    );
  }

  return find.ancestor(
    of: find.text('Lihat detail kendaraan'),
    matching: find.byWidgetPredicate(
      (widget) => widget is AppCard && widget.onTap != null,
    ),
  );
}

// Menampilkan kartu dan mengambil semantic node aktif
Future<SemanticsNode> _preparePreviewCard(
  WidgetTester tester,
  _CardScenario scenario,
) async {
  final cardFinder = _findPreviewCard(scenario);

  await scrollToPreview(tester, cardFinder);
  await _finishAnimation(tester);

  expect(cardFinder, findsOneWidget);

  final node = _getInteractiveCardNode(tester, cardFinder);

  _printCardSemantics(scenario.name, node);

  _expectCardContent(node, scenario.cardContent);

  // Memastikan label AppCard tidak tercampur dengan section lain
  if (scenario.id == 'CRD-09') {
    final data = node.getSemanticsData();

    final actualLabel = _normalizeText(data.label);
    final expectedLabel = _normalizeText(scenario.cardContent.join(' '));

    expect(
      actualLabel,
      equals(expectedLabel),
      reason: 'Semantic label AppCard harus terisolasi.',
    );

    _expectInteractiveRole(node);

    debugPrint('Semantic label isolation: PASS');
  }

  return node;
}

// Mencari teks yang berada di dalam modal
Finder _findModalText(String text) {
  return find.descendant(
    of: find.byType(CardDetailPreview),
    matching: find.text(text),
  );
}

// Memastikan informasi modal tersedia pada semantic tree
Future<void> _expectModalSemanticText(
  WidgetTester tester,
  String expected,
) async {
  final textFinder = _findModalText(expected);

  expect(
    textFinder,
    findsWidgets,
    reason: 'Teks modal "$expected" tidak ditemukan.',
  );

  final target = textFinder.first;

  await tester.ensureVisible(target);
  await _finishAnimation(tester);

  final node = tester.getSemantics(target);
  final data = node.getSemanticsData();

  final content = _normalizeText('${data.label} ${data.value} ${data.hint}');

  expect(
    content,
    contains(_normalizeText(expected)),
    reason: 'Informasi modal "$expected" harus dapat diakses.',
  );
}

// Memeriksa seluruh informasi modal detail
Future<void> _expectModalContent(
  WidgetTester tester,
  _CardScenario scenario,
) async {
  final modalFinder = find.byType(CardDetailPreview);

  expect(modalFinder, findsOneWidget);

  final modal = tester.widget<CardDetailPreview>(modalFinder);

  expect(modal.title, scenario.detailTitle);
  expect(modal.value, scenario.detailValue);
  expect(modal.subtitle, scenario.detailSubtitle);
  expect(modal.items.length, scenario.detailItems.length);

  await _expectModalSemanticText(tester, scenario.detailTitle);

  await _expectModalSemanticText(tester, scenario.detailValue);

  await _expectModalSemanticText(tester, scenario.detailSubtitle);

  await _expectModalSemanticText(tester, 'Detail Informasi');

  for (final entry in scenario.detailItems.entries) {
    expect(
      modal.items.any(
        (item) => item.label == entry.key && item.value == entry.value,
      ),
      isTrue,
      reason: 'Pasangan data detail harus sesuai.',
    );

    await _expectModalSemanticText(tester, entry.key);

    await _expectModalSemanticText(tester, entry.value);

    debugPrint(
      'Detail semantic content: '
      '${entry.key} = ${entry.value} [PASS]',
    );
  }

  debugPrint(
    '${scenario.name}: '
    '${scenario.detailItems.length}/'
    '${scenario.detailItems.length} detail items verified.',
  );
}

// Mencari tombol Tutup khusus di dalam modal
Finder _findModalCloseButton() {
  return find.descendant(
    of: find.byType(CardDetailPreview),
    matching: find.byWidgetPredicate(
      (widget) => widget is AppButton && widget.label == 'Tutup',
    ),
  );
}

// Mengambil semantic node tombol penutup modal
Future<SemanticsNode> _getModalCloseNode(WidgetTester tester) async {
  final closeButton = _findModalCloseButton();

  expect(closeButton, findsOneWidget);

  await tester.ensureVisible(closeButton);
  await _finishAnimation(tester);

  final root = tester.getSemantics(closeButton);
  final tapNodes = _collectTapNodes(root);

  expect(tapNodes, hasLength(1));

  final node = tapNodes.single;

  _expectInteractiveRole(node);
  _expectCardContent(node, ['Tutup']);

  _printCardSemantics('Modal Close Button', node);

  return node;
}

// Menutup modal menggunakan semantic action
Future<void> _closeModalSemantically(WidgetTester tester) async {
  final node = await _getModalCloseNode(tester);

  await _performSemanticTap(tester, node);

  expect(find.byType(CardDetailPreview), findsNothing);
}

// Memastikan tidak ada exception selama pengujian
void _expectNoException(WidgetTester tester) {
  expect(tester.takeException(), isNull);
}

void main() {
  group('SEM-05 Interactive Card Semantics', () {
    for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
      final themeName = themeMode == ThemeMode.light
          ? 'Light Mode'
          : 'Dark Mode';

      group(themeName, () {
        testWidgets('CRD-01 Interactive AppCard role', (tester) async {
          await _configureScreen(tester);

          await _pumpCard(
            tester,
            themeMode: themeMode,
            child: _buildAppCard(onTap: () {}),
          );

          final node = _getInteractiveCardNode(tester, find.byType(AppCard));

          _printCardSemantics('CRD-01 AppCard', node);

          _expectInteractiveRole(node);

          _expectNoException(tester);
        });

        testWidgets('CRD-02 AppCard accessible content', (tester) async {
          await _configureScreen(tester);

          await _pumpCard(
            tester,
            themeMode: themeMode,
            child: _buildAppCard(onTap: () {}),
          );

          final node = _getInteractiveCardNode(tester, find.byType(AppCard));

          _printCardSemantics('CRD-02 AppCard Content', node);

          _expectCardContent(node, [_appCardTitle, _appCardSubtitle]);

          expect(find.text(_appCardTitle), findsOneWidget);

          expect(find.text(_appCardSubtitle), findsOneWidget);

          _expectNoException(tester);
        });

        testWidgets('CRD-03 AppCard semantic tap callback', (tester) async {
          await _configureScreen(tester);

          int callbackCount = 0;

          await _pumpCard(
            tester,
            themeMode: themeMode,
            child: _buildAppCard(
              onTap: () {
                callbackCount++;
              },
            ),
          );

          expect(callbackCount, 0);

          for (int index = 0; index < 3; index++) {
            final node = _getInteractiveCardNode(tester, find.byType(AppCard));

            await _performSemanticTap(tester, node);

            expect(callbackCount, index + 1);
          }

          debugPrint(
            'AppCard semantic callbacks: '
            '$callbackCount/3 PASS',
          );

          _expectNoException(tester);
        });

        testWidgets('CRD-04 Noninteractive AppCard', (tester) async {
          await _configureScreen(tester);

          await _pumpCard(tester, themeMode: themeMode, child: _buildAppCard());

          _expectNoninteractiveCard(tester, find.byType(AppCard), [
            _appCardTitle,
            _appCardSubtitle,
          ]);

          debugPrint(
            'Noninteractive AppCard: '
            'no tap action, no button role.',
          );

          _expectNoException(tester);
        });

        testWidgets('CRD-05 Interactive BentoCard role', (tester) async {
          await _configureScreen(tester);

          await _pumpCard(
            tester,
            themeMode: themeMode,
            child: _buildBentoCard(onTap: () {}),
          );

          final node = _getInteractiveCardNode(tester, find.byType(BentoCard));

          _printCardSemantics('CRD-05 BentoCard', node);

          _expectInteractiveRole(node);

          _expectNoException(tester);
        });

        testWidgets('CRD-06 BentoCard accessible content', (tester) async {
          await _configureScreen(tester);

          await _pumpCard(
            tester,
            themeMode: themeMode,
            child: _buildBentoCard(onTap: () {}),
          );

          final node = _getInteractiveCardNode(tester, find.byType(BentoCard));

          _printCardSemantics('CRD-06 BentoCard Content', node);

          _expectCardContent(node, [_bentoTitle, _bentoValue, _bentoSubtitle]);

          expect(find.text(_bentoTitle), findsOneWidget);

          expect(find.text(_bentoValue), findsOneWidget);

          expect(find.text(_bentoSubtitle), findsOneWidget);

          _expectNoException(tester);
        });

        testWidgets('CRD-07 BentoCard semantic tap callback', (tester) async {
          await _configureScreen(tester);

          int callbackCount = 0;

          await _pumpCard(
            tester,
            themeMode: themeMode,
            child: _buildBentoCard(
              onTap: () {
                callbackCount++;
              },
            ),
          );

          expect(callbackCount, 0);

          for (int index = 0; index < 3; index++) {
            final node = _getInteractiveCardNode(
              tester,
              find.byType(BentoCard),
            );

            await _performSemanticTap(tester, node);

            expect(callbackCount, index + 1);
          }

          debugPrint(
            'BentoCard semantic callbacks: '
            '$callbackCount/3 PASS',
          );

          _expectNoException(tester);
        });

        testWidgets('CRD-08 Noninteractive BentoCard', (tester) async {
          await _configureScreen(tester);

          await _pumpCard(
            tester,
            themeMode: themeMode,
            child: _buildBentoCard(),
          );

          _expectNoninteractiveCard(tester, find.byType(BentoCard), [
            _bentoTitle,
            _bentoValue,
            _bentoSubtitle,
          ]);

          expect(find.byIcon(Icons.arrow_outward_rounded), findsNothing);

          debugPrint(
            'Noninteractive BentoCard: '
            'no tap action, no button role, no arrow.',
          );

          _expectNoException(tester);
        });

        // CRD-09 sampai CRD-14 menguji enam modal detail
        for (final scenario in _cardScenarios) {
          testWidgets('${scenario.id} ${scenario.name} detail semantics', (
            tester,
          ) async {
            await _configureScreen(tester);

            await pumpDesignSystemPage(tester, themeMode: themeMode);

            await _finishAnimation(tester);

            final node = await _preparePreviewCard(tester, scenario);

            await _performSemanticTap(tester, node);

            expect(find.byType(CardDetailPreview), findsOneWidget);

            await _expectModalContent(tester, scenario);

            await _closeModalSemantically(tester);

            debugPrint(
              '${scenario.id}: '
              'semantic open, content and close PASS.',
            );

            _expectNoException(tester);
          });
        }

        testWidgets('CRD-15 Bottom sheet close semantic action', (
          tester,
        ) async {
          await _configureScreen(tester);

          await pumpDesignSystemPage(tester, themeMode: themeMode);

          await _finishAnimation(tester);

          final scenario = _cardScenarios.first;

          final cardNode = await _preparePreviewCard(tester, scenario);

          await _performSemanticTap(tester, cardNode);

          expect(find.byType(CardDetailPreview), findsOneWidget);

          final closeNode = await _getModalCloseNode(tester);

          await _performSemanticTap(tester, closeNode);

          expect(find.byType(CardDetailPreview), findsNothing);

          // Memastikan kartu dapat diakses kembali
          final restoredNode = await _preparePreviewCard(tester, scenario);

          expect(
            restoredNode.getSemanticsData().hasAction(SemanticsAction.tap),
            isTrue,
          );

          debugPrint('Modal close and card restoration: PASS');

          _expectNoException(tester);
        });

        testWidgets('CRD-16 Repeated semantic interaction', (tester) async {
          await _configureScreen(tester);

          await pumpDesignSystemPage(tester, themeMode: themeMode);

          await _finishAnimation(tester);

          int openedCount = 0;
          int closedCount = 0;

          final scenarios = [
            _cardScenarios.first,
            _cardScenarios[1],
            _neutralVehicleScenario,
            _cardScenarios.last,
            _neutralVehicleScenario,
          ];

          for (final scenario in scenarios) {
            final node = await _preparePreviewCard(tester, scenario);

            await _performSemanticTap(tester, node);

            expect(find.byType(CardDetailPreview), findsOneWidget);

            final modal = tester.widget<CardDetailPreview>(
              find.byType(CardDetailPreview),
            );

            expect(modal.title, scenario.detailTitle);

            expect(modal.value, scenario.detailValue);

            openedCount++;

            await _closeModalSemantically(tester);

            closedCount++;

            expect(find.byType(CardDetailPreview), findsNothing);

            debugPrint(
              'Repeated interaction $openedCount/5: '
              '${scenario.name} PASS',
            );
          }

          expect(openedCount, 5);
          expect(closedCount, 5);

          debugPrint(
            'Semantic modal openings: '
            '$openedCount/5 PASS',
          );

          debugPrint(
            'Semantic modal dismissals: '
            '$closedCount/5 PASS',
          );

          _expectNoException(tester);
        });
      });
    }
  });
}
