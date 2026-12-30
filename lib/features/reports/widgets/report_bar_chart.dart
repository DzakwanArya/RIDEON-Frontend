import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../shared/widgets/app_card.dart';

import '../models/financial_report_model.dart';

class ReportBarChart extends StatelessWidget {
  final List<ReportChartPoint> points;

  const ReportBarChart({
    super.key,
    required this.points,
  });

  static const _incomeColor =
      Color(0xFF22C55E);

  static const _expenseColor =
      Color(0xFFA78BFA);

  // Menampilkan nominal pada tooltip.
  String _currency(double amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: amount % 1 == 0 ? 0 : 2,
    ).format(amount);
  }

  // Menyingkat nominal pada sumbu grafik.
  String _compact(double amount) {
    return NumberFormat.compact(
      locale: 'id_ID',
    ).format(amount);
  }

  // Menentukan skala maksimum grafik.
  double _getMaxY() {
    double highest = 0;

    for (final point in points) {
      highest = math.max(
        highest,
        math.max(
          point.income,
          point.expense,
        ).toDouble(),
      );
    }

    if (highest == 0) {
      return 100000;
    }

    return highest * 1.25;
  }

  // Menampilkan legenda grafik.
  Widget _legend(
    String label,
    Color color,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 8),

        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final maxY = _getMaxY();

    final hasData = points.any(
      (point) =>
          point.income > 0 ||
          point.expense > 0,
    );

    final barWidth =
        points.length > 7 ? 9.0 : 14.0;

    return AppCard(
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            'Arus keuangan',
            style: theme.textTheme.titleLarge
                ?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 6),

          Text(
            'Perbandingan pemasukan dan pengeluaran',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 16),

          Wrap(
            spacing: 20,
            runSpacing: 8,
            children: [
              _legend(
                'Pemasukan',
                _incomeColor,
              ),
              _legend(
                'Pengeluaran',
                _expenseColor,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Menampilkan kondisi grafik kosong.
          if (!hasData)
            const SizedBox(
              height: 180,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.bar_chart_rounded,
                      size: 48,
                    ),
                    SizedBox(height: 12),
                    Text('Belum ada data grafik'),
                  ],
                ),
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final chartWidth = math.max(
                  constraints.maxWidth,
                  points.length * 38.0 + 48,
                );

                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: chartWidth,
                    height: 250,
                    child: BarChart(
                      BarChartData(
                        minY: 0,
                        maxY: maxY,
                        alignment:
                            BarChartAlignment.spaceAround,

                        // Tooltip detail nominal.
                        barTouchData: BarTouchData(
                          enabled: true,
                          touchTooltipData:
                              BarTouchTooltipData(
                                getTooltipColor: (_) =>
                                    theme.colorScheme
                                        .inverseSurface,
                                getTooltipItem: (
                                  group,
                                  groupIndex,
                                  rod,
                                  rodIndex,
                                ) {
                                  final label =
                                      rodIndex == 0
                                      ? 'Pemasukan'
                                      : 'Pengeluaran';

                                  return BarTooltipItem(
                                    '$label\n'
                                    '${_currency(rod.toY)}',
                                    TextStyle(
                                      color: theme
                                          .colorScheme
                                          .onInverseSurface,
                                      fontWeight:
                                          FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  );
                                },
                              ),
                        ),

                        // Menampilkan garis bantu grafik.
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: maxY / 4,
                          getDrawingHorizontalLine:
                              (value) {
                            return FlLine(
                              color: theme.dividerColor
                                  .withValues(
                                    alpha: 0.25,
                                  ),
                              strokeWidth: 1,
                              dashArray: [4, 4],
                            );
                          },
                        ),

                        borderData: FlBorderData(
                          show: false,
                        ),

                        // Menentukan label sumbu grafik.
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: false,
                            ),
                          ),

                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: false,
                            ),
                          ),

                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 48,
                              interval: maxY / 4,
                              getTitlesWidget: (
                                value,
                                meta,
                              ) {
                                return Text(
                                  _compact(value),
                                  style: theme
                                      .textTheme.bodySmall
                                      ?.copyWith(
                                        fontSize: 10,
                                      ),
                                );
                              },
                            ),
                          ),

                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 32,
                              interval: 1,
                              getTitlesWidget: (
                                value,
                                meta,
                              ) {
                                final index =
                                    value.toInt();

                                if (index < 0 ||
                                    index >=
                                        points.length) {
                                  return const SizedBox
                                      .shrink();
                                }

                                return Padding(
                                  padding:
                                      const EdgeInsets.only(
                                        top: 10,
                                      ),
                                  child: Text(
                                    points[index].label,
                                    style: theme
                                        .textTheme.bodySmall
                                        ?.copyWith(
                                          fontSize: 10,
                                        ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),

                        // Membentuk batang grafik.
                        barGroups: List.generate(
                          points.length,
                          (index) {
                            final point = points[index];

                            return BarChartGroupData(
                              x: index,
                              barsSpace: 4,
                              barRods: [
                                BarChartRodData(
                                  toY: point.income
                                      .toDouble(),
                                  color: _incomeColor,
                                  width: barWidth,
                                  borderRadius:
                                      const BorderRadius
                                          .vertical(
                                            top: Radius
                                                .circular(5),
                                          ),
                                ),
                                BarChartRodData(
                                  toY: point.expense
                                      .toDouble(),
                                  color: _expenseColor,
                                  width: barWidth,
                                  borderRadius:
                                      const BorderRadius
                                          .vertical(
                                            top: Radius
                                                .circular(5),
                                          ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}