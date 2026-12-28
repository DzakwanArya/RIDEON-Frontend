import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../shared/widgets/app_card.dart';
import '../models/financial_report_model.dart';

class ReportSummaryCard extends StatelessWidget {
  final FinancialReportModel report;

  const ReportSummaryCard({
    super.key,
    required this.report,
  });

  String _currency(int amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    ).format(amount);
  }

  // Menampilkan ringkasan saldo.
  Widget _balanceItem(
    String label,
    int amount,
    IconData icon,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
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
            _currency(amount),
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

  // Menampilkan kartu statistik.
  Widget _summaryItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    final theme = Theme.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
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
              style: theme.textTheme.titleLarge?.copyWith(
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
    final isProfit = report.netIncome >= 0;
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      children: [
        // Kartu penghasilan bersih.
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
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Penghasilan bersih',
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
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  _currency(report.netIncome),
                  style: theme.textTheme.headlineLarge
                      ?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                report.totalRevenue == 0
                    ? 'Margin belum tersedia'
                    : 'Margin keuntungan '
                        '${report.profitMargin.toStringAsFixed(1)}%',
                style: const TextStyle(
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 20),
              const Divider(color: Colors.white24),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _balanceItem(
                      'Pemasukan',
                      report.totalRevenue,
                      Icons.arrow_downward_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _balanceItem(
                      'Pengeluaran',
                      report.totalExpense,
                      Icons.arrow_upward_rounded,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Grid statistik laporan.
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
                    'Pendapatan order',
                    _currency(report.totalIncome),
                    Icons.trending_up_rounded,
                    isDark
                        ? const Color(0xFF86EFAC)
                        : const Color(0xFF15803D),
                  ),
                ),
                SizedBox(
                  width: width,
                  child: _summaryItem(
                    context,
                    'Tip customer',
                    _currency(report.totalTips),
                    Icons.volunteer_activism_outlined,
                    isDark
                        ? const Color(0xFF5EEAD4)
                        : const Color(0xFF0F766E),
                  ),
                ),
                SizedBox(
                  width: width,
                  child: _summaryItem(
                    context,
                    'Pengeluaran',
                    _currency(report.totalExpense),
                    Icons.receipt_long_outlined,
                    isDark
                        ? const Color(0xFFC4B5FD)
                        : const Color(0xFF7C3AED),
                  ),
                ),
                SizedBox(
                  width: width,
                  child: _summaryItem(
                    context,
                    'Total transaksi',
                    report.totalTransactions.toString(),
                    Icons.analytics_outlined,
                    isDark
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