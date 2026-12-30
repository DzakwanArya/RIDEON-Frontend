import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/money.dart';
import '../../../core/utils/money_formatter.dart';

import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_error_state.dart';
import '../../../shared/widgets/app_loading.dart';

import '../../income/providers/income_provider.dart';
import '../../expense/providers/expense_provider.dart';

import '../dto/financial_report_dto.dart';
import '../models/financial_report_model.dart';
import '../providers/financial_report_provider.dart';

import '../widgets/report_bar_chart.dart';
import '../widgets/report_expense_chart.dart';
import '../widgets/report_summary_card.dart';

/// Halaman laporan keuangan dari REST API.
class FinancialReportPage extends StatelessWidget {
  const FinancialReportPage({super.key});

  // Mengubah tanggal menjadi format tampilan.
  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  // Mengambil tanggal kalender tanpa jam.
  DateTime _calendarDate(DateTime date) {
    return DateTime.utc(
      date.year,
      date.month,
      date.day,
    );
  }

  // Memeriksa tanggal transaksi dalam periode laporan.
  bool _isWithinPeriod(
    DateTime date,
    FinancialReportDto report,
  ) {
    final value = _calendarDate(date);

    final start = _calendarDate(
      report.startDate,
    );

    final end = _calendarDate(
      report.endDate,
    );

    return !value.isBefore(start) &&
        !value.isAfter(end);
  }

  // Membentuk rincian transaksi dengan nominal persis.
  _ReportBreakdown? _buildBreakdown<T>({
    required Iterable<T> items,
    required String Function(T item) getLabel,
    required int Function(T item) getMinorUnits,
    required Money expectedTotal,
  }) {
    final values = <String, BigInt>{};

    var total = BigInt.zero;
    var count = 0;

    for (final item in items) {
      final label = getLabel(item);
      final minorUnits = getMinorUnits(item);

      if (minorUnits < 0) {
        return null;
      }

      final amount = BigInt.from(minorUnits);

      values.update(
        label,
        (value) => value + amount,
        ifAbsent: () => amount,
      );

      total += amount;
      count++;
    }

    // Mencocokkan rincian dengan total laporan backend.
    if (total != BigInt.from(
      expectedTotal.minorUnits,
    )) {
      return null;
    }

    final entries = values.entries.toList()
      ..sort(
        (a, b) => b.value.compareTo(a.value),
      );

    return _ReportBreakdown(
      values: Map<String, Money>.fromEntries(
        entries.map(
          (item) => MapEntry(
            item.key,
            Money.fromMinorUnits(
              item.value.toInt(),
            ),
          ),
        ),
      ),
      count: count,
    );
  }

  // Mengelompokkan pengeluaran berdasarkan kategori.
  _ReportBreakdown? _expenseBreakdown(
    ExpenseProvider provider,
    FinancialReportDto report,
  ) {
    if (!provider.hasLoaded ||
        provider.isLoading ||
        provider.isSaving ||
        provider.error != null) {
      return null;
    }

    return _buildBreakdown(
      items: provider.transactions.where(
        (item) => _isWithinPeriod(
          item.date,
          report,
        ),
      ),
      getLabel: (item) => item.category,
      getMinorUnits: (item) =>
          item.amountMinorUnits,
      expectedTotal: report.totalExpense,
    );
  }

  // Mengelompokkan pendapatan berdasarkan platform.
  _ReportBreakdown? _incomeBreakdown(
    IncomeProvider provider,
    FinancialReportDto report,
  ) {
    if (!provider.hasLoaded ||
        provider.isLoading ||
        provider.isSaving ||
        provider.error != null) {
      return null;
    }

    return _buildBreakdown(
      items: provider.transactions.where(
        (item) => _isWithinPeriod(
          item.date,
          report,
        ),
      ),
      getLabel: (item) => item.platform,
      getMinorUnits: (item) =>
          item.totalMinorUnits,
      expectedTotal: report.totalIncome,
    );
  }

  // Memuat ulang laporan dan transaksi.
  Future<void> _refresh(
    BuildContext context,
  ) async {
    final report =
        context.read<FinancialReportProvider>();

    final income =
        context.read<IncomeProvider>();

    final expense =
        context.read<ExpenseProvider>();

    await Future.wait([
      report.refresh(),
      income.loadTransactions(),
      expense.loadTransactions(),
    ]);
  }

  // Memilih tanggal laporan biasa.
  Future<void> _pickDate(
    BuildContext context,
    FinancialReportProvider provider,
  ) async {
    final today = provider.todayJakarta;
    final selectedDate = provider.selectedDate;

    final initialDate =
        selectedDate.isAfter(today)
            ? today
            : selectedDate;

    final minimumDate =
        initialDate.isBefore(DateTime(1900))
            ? initialDate
            : DateTime(1900);

    final selected = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: minimumDate,
      lastDate: today,
      helpText: 'Pilih tanggal laporan',
    );

    if (!context.mounted || selected == null) {
      return;
    }

    await provider.selectDate(selected);
  }

  // Memilih rentang tanggal laporan custom.
  Future<void> _pickDateRange(
    BuildContext context,
    FinancialReportProvider provider,
  ) async {
    final today = provider.todayJakarta;

    final rawStart =
        provider.selectedStartDate ?? today;

    final rawEnd =
        provider.selectedEndDate ?? today;

    final start = rawStart.isAfter(today)
        ? today
        : rawStart;

    final end = rawEnd.isAfter(today)
        ? today
        : rawEnd;

    final initialRange = DateTimeRange(
      start: start.isAfter(end) ? end : start,
      end: end,
    );

    final minimumDate =
        initialRange.start.isBefore(DateTime(1900))
            ? initialRange.start
            : DateTime(1900);

    final selected = await showDateRangePicker(
      context: context,
      firstDate: minimumDate,
      lastDate: today,
      initialDateRange: initialRange,
      helpText: 'Pilih rentang laporan',
      saveText: 'Terapkan',
    );

    if (!context.mounted || selected == null) {
      return;
    }

    final totalDays = _calendarDate(
      selected.end,
    ).difference(
      _calendarDate(selected.start),
    ).inDays + 1;

    if (totalDays > 366) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Rentang laporan maksimal 366 hari.',
          ),
        ),
      );

      return;
    }

    await provider.loadCustom(
      startDate: selected.start,
      endDate: selected.end,
    );
  }

  // Mengubah periode laporan.
  Future<void> _selectPeriod(
    BuildContext context,
    FinancialReportProvider provider,
    ReportApiPeriod period,
  ) async {
    if (period == ReportApiPeriod.custom) {
      await _pickDateRange(
        context,
        provider,
      );

      return;
    }

    await provider.selectPeriod(period);
  }

  // Menampilkan header laporan.
  Widget _buildHeader(
    BuildContext context,
  ) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                'Laporan Keuangan',
                style:
                    theme.textTheme.headlineSmall?.copyWith(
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
            color: theme.colorScheme.primary.withValues(
              alpha: 0.15,
            ),
            borderRadius:
                BorderRadius.circular(16),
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

  // Menampilkan pilihan periode laporan.
  Widget _buildPeriodFilter(
    BuildContext context,
    FinancialReportProvider provider,
  ) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: ReportApiPeriod.values.map(
        (period) {
          return ChoiceChip(
            label: Text(period.label),
            selected: provider.period == period,
            showCheckmark: false,
            onSelected: (selected) {
              if (!selected) return;

              _selectPeriod(
                context,
                provider,
                period,
              );
            },
          );
        },
      ).toList(),
    );
  }

  // Membuat judul periode laporan.
  String _periodDateLabel(
    FinancialReportProvider provider,
  ) {
    final report = provider.report;

    if (report != null) {
      final start =
          _formatDate(report.startDate);

      final end =
          _formatDate(report.endDate);

      if (start == end) {
        return start;
      }

      return '$start â€“ $end';
    }

    if (provider.period == ReportApiPeriod.custom) {
      final start =
          provider.selectedStartDate;

      final end =
          provider.selectedEndDate;

      if (start != null && end != null) {
        return '${_formatDate(start)} â€“ '
            '${_formatDate(end)}';
      }
    }

    return _formatDate(
      provider.selectedDate,
    );
  }

  // Navigasi tanggal dan periode laporan.
  Widget _buildDateNavigation(
    BuildContext context,
    FinancialReportProvider provider,
  ) {
    final isCustom =
        provider.period == ReportApiPeriod.custom;

    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: 6,
        vertical: 8,
      ),
      child: Row(
        children: [
          if (!isCustom)
            IconButton(
              tooltip: 'Periode sebelumnya',
              onPressed: provider.canGoPrevious
                  ? provider.previousPeriod
                  : null,
              icon: const Icon(
                Icons.chevron_left_rounded,
              ),
            ),
          Expanded(
            child: InkWell(
              borderRadius:
                  BorderRadius.circular(12),
              onTap: () {
                if (isCustom) {
                  _pickDateRange(
                    context,
                    provider,
                  );
                } else {
                  _pickDate(
                    context,
                    provider,
                  );
                }
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 8,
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
                        _periodDateLabel(provider),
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
          if (!isCustom)
            IconButton(
              tooltip: 'Periode berikutnya',
              onPressed: provider.canGoNext
                  ? provider.nextPeriod
                  : null,
              icon: const Icon(
                Icons.chevron_right_rounded,
              ),
            ),
        ],
      ),
    );
  }

  // Menampilkan grafik dari series backend.
  Widget _buildReportChart(
    FinancialReportDto report,
  ) {
    final points = report.series.map(
      (item) {
        return ReportChartPoint(
          label: DateFormat('dd/MM').format(
            item.date,
          ),
          income: item.totalIncome.rupiah,
          expense: item.totalExpense.rupiah,
        );
      },
    ).toList();

    return ReportBarChart(
      points: points,
    );
  }

  // Menampilkan pendapatan berdasarkan platform.
  Widget _buildPlatformReport(
    BuildContext context,
    Map<String, Money> platforms,
    Money totalIncome,
  ) {
    final theme = Theme.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            'Pendapatan per platform',
            style:
                theme.textTheme.titleLarge?.copyWith(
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
              padding:
                  EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text('Belum ada pendapatan'),
              ),
            )
          else
            ...platforms.entries.map(
              (item) {
                final percentage =
                    totalIncome.isZero
                        ? 0.0
                        : (item.value.minorUnits /
                                totalIncome.minorUnits)
                            .clamp(0.0, 1.0)
                            .toDouble();

                return Padding(
                  padding: const EdgeInsets.only(
                    bottom: 20,
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary
                                  .withValues(alpha: 0.15),
                              borderRadius:
                                  BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.two_wheeler_rounded,
                              color:
                                  theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              item.key,
                              style: const TextStyle(
                                fontWeight:
                                    FontWeight.w700,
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
                                fontWeight:
                                    FontWeight.w800,
                              ),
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
                                color:
                                    theme.colorScheme.primary,
                                backgroundColor:
                                    theme.colorScheme.primary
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
      ),
    );
  }

  // Menampilkan rincian yang belum sinkron.
  Widget _buildUnavailableBreakdown(
    BuildContext context,
    String title,
  ) {
    final theme = Theme.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          const Text(
            'Rincian belum tersedia atau belum sesuai '
            'dengan total laporan backend.',
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () {
              _refresh(context);
            },
            icon: const Icon(
              Icons.refresh_rounded,
            ),
            label: const Text(
              'Perbarui Data',
            ),
          ),
        ],
      ),
    );
  }

  // Menampilkan kondisi keuangan pada periode laporan.
  Widget _buildReportInfo(
    BuildContext context,
    FinancialReportDto report,
  ) {
    final theme = Theme.of(context);

    final message = !report.hasTransactions
        ? 'Tidak ada nominal transaksi pada periode ini.'
        : report.isLoss
            ? 'Pengeluaran lebih besar dari pemasukan '
                'pada periode ini.'
            : report.isBreakEven
                ? 'Pemasukan dan pengeluaran seimbang.'
                : 'Pemasukan lebih besar dari pengeluaran '
                    'pada periode ini.';

    return AppCard(
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            report.isLoss
                ? Icons.warning_amber_rounded
                : Icons.info_outline_rounded,
            color: report.isLoss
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
    final provider =
        context.watch<FinancialReportProvider>();

    final income =
        context.watch<IncomeProvider>();

    final expense =
        context.watch<ExpenseProvider>();

    final report = provider.report;

    // Menampilkan rincian hanya jika data tersedia dan sesuai.
    final incomeBreakdown =
        report == null || provider.isStale
            ? null
            : _incomeBreakdown(
                income,
                report,
              );

    final expenseBreakdown =
        report == null || provider.isStale
            ? null
            : _expenseBreakdown(
                expense,
                report,
              );

    final transactionCount =
        incomeBreakdown != null &&
                expenseBreakdown != null
            ? incomeBreakdown.count +
                expenseBreakdown.count
            : null;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 800,
            ),
            child: RefreshIndicator(
              onRefresh: () {
                return _refresh(context);
              },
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
                  // Header halaman laporan.
                  _buildHeader(context),
                  const SizedBox(height: 24),

                  // Filter periode laporan.
                  _buildPeriodFilter(
                    context,
                    provider,
                  ),
                  const SizedBox(height: 16),

                  // Navigasi tanggal.
                  _buildDateNavigation(
                    context,
                    provider,
                  ),
                  const SizedBox(height: 24),

                  // Kondisi loading.
                  if (report == null &&
                      provider.isLoading)
                    const AppLoading(
                      message: 'Memuat laporan keuangan...',
                    )
                  else if (report == null)
                    AppErrorState(
                      title: 'Laporan belum tersedia',
                      description: provider.error,
                      onRetry: provider.refresh,
                    )
                  else ...[
                    // Menampilkan proses refresh.
                    if (provider.isLoading) ...[
                      const LinearProgressIndicator(),
                      const SizedBox(height: 12),
                    ],

                    if (provider.hasError) ...[
                      AppErrorState(
                        title: 'Gagal memperbarui laporan',
                        description:
                            '${provider.error ?? ''}\n'
                            'Menampilkan laporan terakhir '
                            'yang berhasil dimuat.',
                        onRetry: provider.refresh,
                      ),
                      const SizedBox(height: 16),
                    ] else if (provider.isStale) ...[
                      const Text(
                        'Laporan sedang diperbarui.',
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Total keuangan dari backend.
                    ReportSummaryCard(
                      report: report,
                      transactionCount: transactionCount,
                    ),
                    const SizedBox(height: 24),

                    // Informasi kondisi keuangan.
                    _buildReportInfo(
                      context,
                      report,
                    ),
                    const SizedBox(height: 24),

                    // Grafik arus keuangan.
                    _buildReportChart(report),
                    const SizedBox(height: 24),

                    // Rincian pengeluaran dari Expense API.
                    if (expenseBreakdown != null)
                      ReportExpenseChart(
                        categories:
                            expenseBreakdown.values,
                      )
                    else
                      _buildUnavailableBreakdown(
                        context,
                        'Kategori pengeluaran',
                      ),
                    const SizedBox(height: 24),

                    // Rincian pendapatan dari Income API.
                    if (incomeBreakdown != null)
                      _buildPlatformReport(
                        context,
                        incomeBreakdown.values,
                        report.totalIncome,
                      )
                    else
                      _buildUnavailableBreakdown(
                        context,
                        'Pendapatan per platform',
                      ),

                    const SizedBox(height: 24),

                    Text(
                      'RIDEON â€¢ Financial Report',
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Rincian transaksi berdasarkan periode laporan.
class _ReportBreakdown {
  final Map<String, Money> values;
  final int count;

  const _ReportBreakdown({
    required this.values,
    required this.count,
  });
}
