import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../shared/widgets/app_card.dart';

class ReportExpenseChart extends StatefulWidget {
  final Map<String, int> categories;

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
  int _selectedIndex = -1;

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

  String _currency(int value) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    ).format(value);
  }

  Color _getColor(int index) {
    return _colors[index % _colors.length];
  }

  @override
  void didUpdateWidget(
    covariant ReportExpenseChart oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.categories != widget.categories) {
      _selectedIndex = -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final entries = widget.categories.entries
        .where((item) => item.value > 0)
        .toList();

    final total = entries.fold<int>(
      0,
      (sum, item) => sum + item.value,
    );

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Kategori pengeluaran',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Ketahui pengeluaran terbesarmu.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 24),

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
            // Diagram kategori pengeluaran.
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
                              _selectedIndex = -1;
                            } else {
                              _selectedIndex = index;
                            }
                          });
                        },
                      ),
                      sections: List.generate(
                        entries.length,
                        (index) {
                          final item = entries[index];
                          final selected =
                              index == _selectedIndex;

                          return PieChartSectionData(
                            color: _getColor(index),
                            value: item.value.toDouble(),
                            radius: selected ? 36 : 28,
                            showTitle: false,
                          );
                        },
                      ),
                    ),
                  ),

                  // Nominal pada bagian tengah diagram.
                  IgnorePointer(
                    child: SizedBox(
                      width: 115,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _selectedIndex >= 0
                                ? entries[_selectedIndex].key
                                : 'Total',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 6),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _currency(
                                _selectedIndex >= 0
                                    ? entries[_selectedIndex].value
                                    : total,
                              ),
                              style: theme.textTheme.titleMedium
                                  ?.copyWith(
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

            // Rincian setiap kategori.
            ...List.generate(entries.length, (index) {
              final item = entries[index];
              final percentage = item.value / total;

              return Padding(
                padding: const EdgeInsets.only(bottom: 20),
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
                        Text(
                          _currency(item.value),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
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
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}