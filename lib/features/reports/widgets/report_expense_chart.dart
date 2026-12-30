import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/utils/money.dart';
import '../../../core/utils/money_formatter.dart';

import '../../../shared/widgets/app_card.dart';

/// Grafik pengeluaran berdasarkan kategori.
class ReportExpenseChart extends StatefulWidget {
  final Map<String, Money> categories;

  const ReportExpenseChart({
    super.key,
    required this.categories,
  });

  @override
  State<ReportExpenseChart> createState() =>
      _ReportExpenseChartState();
}

class _ReportExpenseChartState
    extends State<ReportExpenseChart> {
  String? _selectedCategory;

  static const _colors = [
    Color(0xFF22C55E),
    Color(0xFFA78BFA),
    Color(0xFFF59E0B),
    Color(0xFF38BDF8),
    Color(0xFFF472B6),
    Color(0xFF14B8A6),
    Color(0xFFFB7185),
    Color(0xFF94A3B8),
  ];

  // Menentukan warna kategori.
  Color _getColor(int index) {
    return _colors[index % _colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final entries = widget.categories.entries
        .where(
          (item) => item.value.isPositive,
        )
        .toList();

    final total = entries.fold<Money>(
      Money.zero,
      (sum, item) => sum + item.value,
    );

    final selectedAmount =
        widget.categories[_selectedCategory];

    final hasSelected =
        selectedAmount != null &&
        selectedAmount.isPositive;

    return AppCard(
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            'Kategori pengeluaran',
            style:
                theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Rincian transaksi pada periode laporan.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 24),

          // Menampilkan kondisi tanpa pengeluaran.
          if (entries.isEmpty)
            const SizedBox(
              height: 160,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.pie_chart_outline_rounded,
                      size: 48,
                    ),
                    SizedBox(height: 12),
                    Text('Belum ada pengeluaran'),
                  ],
                ),
              ),
            )
          else ...[
            // Diagram pengeluaran per kategori.
            SizedBox(
              height: 220,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PieChart(
                    PieChartData(
                      startDegreeOffset: -90,
                      sectionsSpace: 3,
                      centerSpaceRadius: 65,
                      pieTouchData: PieTouchData(
                        touchCallback: (event, response) {
                          final index = response
                              ?.touchedSection
                              ?.touchedSectionIndex;

                          setState(() {
                            if (!event
                                    .isInterestedForInteractions ||
                                index == null ||
                                index < 0 ||
                                index >= entries.length) {
                              _selectedCategory = null;
                            } else {
                              _selectedCategory =
                                  entries[index].key;
                            }
                          });
                        },
                      ),
                      sections: List.generate(
                        entries.length,
                        (index) {
                          final item = entries[index];

                          final selected =
                              item.key == _selectedCategory;

                          return PieChartSectionData(
                            color: _getColor(index),
                            value: item.value.rupiah,
                            radius: selected ? 36 : 28,
                            showTitle: false,
                          );
                        },
                      ),
                    ),
                  ),

                  // Menampilkan nominal kategori terpilih.
                  IgnorePointer(
                    child: SizedBox(
                      width: 115,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            hasSelected
                                ? _selectedCategory!
                                : 'Total',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 6),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              MoneyFormatter.currency(
                                hasSelected
                                    ? selectedAmount
                                    : total,
                              ),
                              style:
                                  theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Rincian nominal setiap kategori.
            ...List.generate(
              entries.length,
              (index) {
                final item = entries[index];

                final percentage =
                    total.isZero
                        ? 0.0
                        : (item.value.minorUnits /
                                total.minorUnits)
                            .clamp(0.0, 1.0)
                            .toDouble();

                return Padding(
                  padding:
                      const EdgeInsets.only(bottom: 20),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: _getColor(index),
                              borderRadius:
                                  BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              item.key,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              MoneyFormatter.currency(
                                item.value,
                              ),
                              textAlign: TextAlign.end,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: percentage,
                                minHeight: 7,
                                color: _getColor(index),
                                backgroundColor:
                                    _getColor(index)
                                        .withValues(alpha: 0.12),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '${(percentage * 100).toStringAsFixed(1)}%',
                            style:
                                theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}