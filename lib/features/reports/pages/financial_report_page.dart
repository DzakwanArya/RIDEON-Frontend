import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_error_state.dart';
import '../../../shared/widgets/app_loading.dart';
import '../../expense/providers/expense_provider.dart';
import '../../income/providers/income_provider.dart';
import '../models/financial_report_model.dart';
import '../widgets/report_bar_chart.dart';
import '../widgets/report_expense_chart.dart';
import '../widgets/report_summary_card.dart';

class FinancialReportPage extends StatefulWidget {
  const FinancialReportPage({super.key});

  @override
  State<FinancialReportPage> createState() =>
      _FinancialReportPageState();
}

class _FinancialReportPageState
    extends State<FinancialReportPage> {
  ReportPeriod _period = ReportPeriod.weekly;

  DateTime _selectedDate = DateUtils.dateOnly(
    DateTime.now(),
  );

  static const _months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  String _currency(int value) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    ).format(value);
  }

  String _formatDate(DateTime date) {
    return '${date.day} '
        '${_months[date.month - 1]} '
        '${date.year}';
  }

  // Menentukan judul periode laporan.
  String _periodLabel(FinancialReportModel report) {
    final start = report.startDate;
    final end = report.lastDate;

    switch (_period) {
      case ReportPeriod.daily:
        return _formatDate(start);

      case ReportPeriod.weekly:
        if (start.month == end.month &&
            start.year == end.year) {
          return '${start.day} – ${end.day} '
              '${_months[end.month - 1]} ${end.year}';
        }

        return '${_formatDate(start)} – ${_formatDate(end)}';

      case ReportPeriod.monthly:
        return '${_months[start.month - 1]} ${start.year}';
    }
  }

  // Menghitung tanggal periode sebelumnya atau berikutnya.
  DateTime _shiftedDate(int direction) {
    final date = _selectedDate;

    switch (_period) {
      case ReportPeriod.daily:
        return DateTime(
          date.year,
          date.month,
          date.day + direction,
        );

      case ReportPeriod.weekly:
        final monday = DateTime(
          date.year,
          date.month,
          date.day - date.weekday + 1,
        );

        return DateTime(
          monday.year,
          monday.month,
          monday.day + direction * 7,
        );

      case ReportPeriod.monthly:
        return DateTime(
          date.year,
          date.month + direction,
          1,
        );
    }
  }

  bool get _canGoNext {
    return !_shiftedDate(1).isAfter(
      DateUtils.dateOnly(DateTime.now()),
    );
  }

  void _changeDate(int direction) {
    final next = _shiftedDate(direction);

    if (next.isAfter(
      DateUtils.dateOnly(DateTime.now()),
    )) {
      return;
    }

    setState(() {
      _selectedDate = next;
    });
  }

  // Memilih tanggal laporan.
  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      helpText: 'Pilih periode laporan',
    );

    if (date != null && mounted) {
      setState(() {
        _selectedDate = date;
      });
    }
  }

  // Memperbarui transaksi.
  Future<void> _refresh() async {
    final income = context.read<IncomeProvider>();
    final expense = context.read<ExpenseProvider>();

    await Future.wait([
      income.loadTransactions(),
      expense.loadTransactions(),
    ]);
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Laporan Keuangan',
                style: theme.textTheme.headlineSmall
                    ?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Pantau perjalanan finansialmu.',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: const Color(0xFF22C55E)
                .withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(
            Icons.analytics_outlined,
            color: theme.colorScheme.primary,
            size: 28,
          ),
        ),
      ],
    );
  }

  // Filter harian, mingguan dan bulanan.
  Widget _buildPeriodFilter() {
    return SegmentedButton<ReportPeriod>(
      showSelectedIcon: false,
      segments: ReportPeriod.values.map((period) {
        return ButtonSegment(
          value: period,
          label: Text(period.label),
        );
      }).toList(),
      selected: {_period},
      onSelectionChanged: (selection) {
        setState(() {
          _period = selection.first;
        });
      },
      style: const ButtonStyle(
        visualDensity: VisualDensity.compact,
      ),
    );
  }

  // Navigasi periode laporan.
  Widget _buildDateNavigation(
    FinancialReportModel report,
  ) {
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: 6,
        vertical: 8,
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Periode sebelumnya',
            onPressed: () => _changeDate(-1),
            icon: const Icon(
              Icons.chevron_left_rounded,
            ),
          ),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: _pickDate,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                ),
                child: Row(
                  mainAxisAlignment:
                      MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.calendar_month_outlined,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        _periodLabel(report),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Periode berikutnya',
            onPressed: _canGoNext
                ? () => _changeDate(1)
                : null,
            icon: const Icon(
              Icons.chevron_right_rounded,
            ),
          ),
        ],
      ),
    );
  }

  // Rincian pendapatan berdasarkan platform.
  Widget _buildPlatformReport(
    BuildContext context,
    FinancialReportModel report,
  ) {
    final theme = Theme.of(context);
    final platforms = report.incomeByPlatform;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pendapatan per platform',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Termasuk pendapatan order dan tip customer.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 20),

          if (platforms.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text('Belum ada pendapatan'),
              ),
            )
          else
            ...platforms.entries.map((item) {
              final percentage = report.totalRevenue == 0
                  ? 0.0
                  : item.value / report.totalRevenue;

              return Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFF22C55E)
                                .withValues(alpha: 0.15),
                            borderRadius:
                                BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.two_wheeler_rounded,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item.key,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          _currency(item.value),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius:
                                BorderRadius.circular(12),
                            child: LinearProgressIndicator(
                              value: percentage,
                              minHeight: 7,
                              color: const Color(0xFF22C55E),
                              backgroundColor:
                                  const Color(0xFF22C55E)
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
      ),
    );
  }

  // Informasi ringkasan periode.
  Widget _buildReportInfo(
    BuildContext context,
    FinancialReportModel report,
  ) {
    final theme = Theme.of(context);

    final message = report.isEmpty
        ? 'Belum ada transaksi pada periode ini.'
        : report.netIncome < 0
            ? 'Pengeluaran lebih besar dari pemasukan '
                'pada periode ini.'
            : report.netIncome == 0
                ? 'Pemasukan dan pengeluaran seimbang.'
                : 'Pemasukan lebih besar dari pengeluaran. '
                    'Pertahankan pengelolaan keuanganmu!';

    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            report.netIncome < 0
                ? Icons.warning_amber_rounded
                : Icons.info_outline_rounded,
            color: report.netIncome < 0
                ? theme.colorScheme.error
                : theme.colorScheme.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(message),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final income = context.watch<IncomeProvider>();
    final expense = context.watch<ExpenseProvider>();

    final hasLoaded =
        income.hasLoaded && expense.hasLoaded;

    final isLoading =
        income.isLoading || expense.isLoading;

    final report = FinancialReportModel.fromTransactions(
      incomes: income.transactions,
      expenses: expense.transactions,
      period: _period,
      selectedDate: _selectedDate,
    );

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 800,
            ),
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                physics:
                    const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  20,
                  24,
                  20,
                  32,
                ),
                children: [
                  _buildHeader(context),
                  const SizedBox(height: 24),
                  _buildPeriodFilter(),
                  const SizedBox(height: 16),
                  _buildDateNavigation(report),
                  const SizedBox(height: 24),

                  if (!hasLoaded && isLoading)
                    const AppLoading(
                      message: 'Memuat laporan keuangan...',
                    )
                  else if (!hasLoaded)
                    AppErrorState(
                      title: 'Gagal memuat laporan',
                      description:
                          income.error ??
                          expense.error ??
                          'Silakan muat ulang laporan.',
                      onRetry: _refresh,
                    )
                  else ...[
                    if (income.error != null ||
                        expense.error != null) ...[
                      Text(
                        'Sebagian data gagal diperbarui.',
                        style: TextStyle(
                          color: Theme.of(context)
                              .colorScheme.error,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Ringkasan keuangan.
                    ReportSummaryCard(report: report),
                    const SizedBox(height: 24),

                    // Grafik arus keuangan.
                    ReportBarChart(
                      points: report.chartPoints(_period),
                    ),
                    const SizedBox(height: 24),

                    // Diagram kategori pengeluaran.
                    ReportExpenseChart(
                      categories: report.expenseByCategory,
                    ),
                    const SizedBox(height: 24),

                    // Pendapatan berdasarkan platform.
                    _buildPlatformReport(context, report),
                    const SizedBox(height: 24),

                    _buildReportInfo(context, report),
                  ],

                  const SizedBox(height: 24),
                  Text(
                    'RIDEON • Ride Smart, Earn More.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}