import 'package:flutter/material.dart';

import '../../../core/utils/money.dart';
import '../../../core/utils/money_formatter.dart';

import '../../../shared/widgets/app_card.dart';

import '../dto/financial_report_dto.dart';

/// Kartu ringkasan laporan keuangan dari backend.
class ReportSummaryCard extends StatelessWidget {
  final FinancialReportDto report;
  final int? transactionCount;

  const ReportSummaryCard({
    super.key,
    required this.report,
    this.transactionCount,
  });

  // Menampilkan informasi pemasukan dan pengeluaran.
  Widget _balanceItem(
    String label,
    Money amount,
    IconData icon,
  ) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: Colors.white70,
          size: 22,
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            MoneyFormatter.currency(amount),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  // Membuat kartu statistik laporan.
  Widget _summaryItem(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    final theme = Theme.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius:
                  BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            label,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style:
                  theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final isProfit =
        !report.netIncome.isNegative;

    final isDark =
        theme.brightness == Brightness.dark;

    return Column(
      children: [
        // Kartu pendapatan bersih.
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isProfit
                  ? const [
                      Color(0xFF14532D),
                      Color(0xFF166534),
                    ]
                  : const [
                      Color(0xFF7F1D1D),
                      Color(0xFF991B1B),
                    ],
            ),
            borderRadius:
                BorderRadius.circular(28),
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Pendapatan bersih',
                      style: TextStyle(
                        color: Colors.white70,
                      ),
                    ),
                  ),
                  Icon(
                    isProfit
                        ? Icons.trending_up_rounded
                        : Icons.trending_down_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Nominal asli dari backend.
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  MoneyFormatter.currency(
                    report.netIncome,
                  ),
                  style:
                      theme.textTheme.headlineLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 10),

              Text(
                report.totalIncome.isZero
                    ? 'Margin belum tersedia'
                    : 'Margin bersih '
                        '${report.profitMargin.toStringAsFixed(1)}%',
                style: const TextStyle(
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 20),
              const Divider(
                color: Colors.white24,
              ),
              const SizedBox(height: 12),

              // Ringkasan pemasukan dan pengeluaran.
              LayoutBuilder(
                builder: (context, constraints) {
                  final income = _balanceItem(
                    'Pemasukan',
                    report.totalIncome,
                    Icons.arrow_downward_rounded,
                  );

                  final expense = _balanceItem(
                    'Pengeluaran',
                    report.totalExpense,
                    Icons.arrow_upward_rounded,
                  );

                  if (constraints.maxWidth < 260) {
                    return Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        income,
                        const SizedBox(height: 16),
                        expense,
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Expanded(child: income),
                      const SizedBox(width: 12),
                      Expanded(child: expense),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Statistik laporan keuangan.
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth >= 300
                ? (constraints.maxWidth - 12) / 2
                : constraints.maxWidth;

            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: width,
                  child: _summaryItem(
                    context,
                    label: 'Pendapatan order',
                    value: MoneyFormatter.currency(
                      report.totalOrderIncome,
                    ),
                    icon: Icons.trending_up_rounded,
                    color: isDark
                        ? const Color(0xFF86EFAC)
                        : const Color(0xFF15803D),
                  ),
                ),
                SizedBox(
                  width: width,
                  child: _summaryItem(
                    context,
                    label: 'Tip customer',
                    value: MoneyFormatter.currency(
                      report.totalTip,
                    ),
                    icon:
                        Icons.volunteer_activism_outlined,
                    color: isDark
                        ? const Color(0xFF5EEAD4)
                        : const Color(0xFF0F766E),
                  ),
                ),
                SizedBox(
                  width: width,
                  child: _summaryItem(
                    context,
                    label: 'Pengeluaran',
                    value: MoneyFormatter.currency(
                      report.totalExpense,
                    ),
                    icon: Icons.receipt_long_outlined,
                    color: isDark
                        ? const Color(0xFFC4B5FD)
                        : const Color(0xFF7C3AED),
                  ),
                ),
                SizedBox(
                  width: width,
                  child: _summaryItem(
                    context,
                    label: 'Total transaksi',
                    value:
                        transactionCount?.toString() ??
                        '—',
                    icon: Icons.analytics_outlined,
                    color: isDark
                        ? const Color(0xFFFBBF24)
                        : const Color(0xFFB45309),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}