import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';

import '../../income/providers/income_provider.dart';
import '../../expense/providers/expense_provider.dart';

import '../dto/financial_report_dto.dart';
import '../repositories/financial_report_repository.dart';

/// Mengelola laporan keuangan dari backend.
class FinancialReportProvider extends ChangeNotifier {
  final FinancialReportRepository repository;

  FinancialReportProvider({
    required this.repository,
    IncomeProvider? incomeProvider,
    ExpenseProvider? expenseProvider,
  }) {
    // Memantau perubahan pendapatan.
    if (incomeProvider != null) {
      _watchSource(
        incomeProvider,
        () => incomeProvider.isSaving,
      );
    }

    // Memantau perubahan pengeluaran.
    if (expenseProvider != null) {
      _watchSource(
        expenseProvider,
        () => expenseProvider.isSaving,
      );
    }
  }

  final Map<ChangeNotifier, VoidCallback> _listeners = {};

  FinancialReportDto? _report;

  FinancialReportQueryDto _query =
      const FinancialReportQueryDto(
        period: ReportApiPeriod.weekly,
      );

  CancelToken? _cancelToken;

  Timer? _refreshTimer;

  int _requestVersion = 0;

  bool _isLoading = false;
  bool _disposed = false;
  bool _isStale = false;

  String? _error;

  // Data laporan dari backend.
  FinancialReportDto? get report => _report;

  FinancialReportQueryDto get query => _query;

  bool get hasLoaded => _report != null;

  bool get isLoading => _isLoading;

  bool get isStale => _isStale;

  bool get hasError => _error != null;

  String? get error => _error;

  // Informasi periode laporan.
  ReportApiPeriod get period => _query.period;

  String get periodLabel => period.label;

  DateTime? get startDate =>
      _report?.startDate;

  DateTime? get endDate =>
      _report?.endDate;

  DateTime? get selectedStartDate =>
      _query.startDate;

  DateTime? get selectedEndDate =>
      _query.endDate;

  // Ringkasan nominal dari backend.
  num? get totalOrderIncome =>
      _report?.totalOrderIncome.rupiah;

  num? get totalTip =>
      _report?.totalTip.rupiah;

  num? get totalIncome =>
      _report?.totalIncome.rupiah;

  num? get totalExpense =>
      _report?.totalExpense.rupiah;

  num? get netIncome =>
      _report?.netIncome.rupiah;

  double? get profitMargin =>
      _report?.profitMargin;

  bool get hasTransactions =>
      _report?.hasTransactions ?? false;

  // Data grafik laporan.
  List<FinancialSeriesDto> get series =>
      _report?.series ?? [];

  // Mengambil tanggal hari ini berdasarkan WIB.
  DateTime get todayJakarta {
    final now = DateTime.now()
        .toUtc()
        .add(const Duration(hours: 7));

    return DateTime(
      now.year,
      now.month,
      now.day,
    );
  }

  DateTime get selectedDate =>
      _query.date ?? todayJakarta;

  // Memperbarui listener selama provider aktif.
  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  // Memantau perubahan data transaksi.
  void _watchSource(
    ChangeNotifier source,
    bool Function() isSaving,
  ) {
    if (_listeners.containsKey(source)) {
      return;
    }

    var wasSaving = isSaving();

    void listener() {
      if (_disposed) return;

      final saving = isSaving();

      final mutationFinished =
          wasSaving && !saving;

      wasSaving = saving;

      if (mutationFinished) {
        _scheduleRefresh();
      }
    }

    _listeners[source] = listener;

    source.addListener(listener);
  }

  // Menjadwalkan pengambilan ulang laporan.
  void _scheduleRefresh() {
    if (_disposed) return;

    _isStale = true;

    _refreshTimer?.cancel();

    _refreshTimer = Timer(
      const Duration(milliseconds: 300),
      () {
        if (!_disposed) {
          refresh();
        }
      },
    );

    _notify();
  }

  // Memuat laporan berdasarkan periode aktif.
  Future<void> loadReport({
    FinancialReportQueryDto? query,
  }) async {
    if (_disposed) return;

    final requestedQuery = query ?? _query;

    Map<String, dynamic> parameters;

    try {
      parameters =
          requestedQuery.toQueryParameters();
    } on ArgumentError catch (exception) {
      _error =
          exception.message?.toString() ??
          'Filter laporan tidak valid.';

      _notify();

      return;
    }

    final queryChanged = !mapEquals(
      parameters,
      _query.toQueryParameters(),
    );

    _refreshTimer?.cancel();

    // Membatalkan request periode sebelumnya.
    _cancelToken?.cancel(
      'Request laporan diperbarui.',
    );

    final cancelToken = CancelToken();

    _cancelToken = cancelToken;

    final version = ++_requestVersion;

    _query = requestedQuery;
    _error = null;
    _isLoading = true;

    // Menghindari penampilan laporan dari periode lama.
    if (queryChanged) {
      _report = null;
      _isStale = false;
    } else {
      _isStale = _report != null;
    }

    _notify();

    try {
      final result = await repository.getReport(
        requestedQuery,
        cancelToken: cancelToken,
      );

      if (_disposed ||
          version != _requestVersion) {
        return;
      }

      if (result.period !=
          requestedQuery.period.apiValue) {
        throw ApiException.invalidResponse();
      }

      _report = result;
      _isStale = false;
    } on ApiException catch (exception) {
      if (_disposed ||
          version != _requestVersion ||
          exception.isCancelled) {
        return;
      }

      _error = exception.message;
      _isStale = _report != null;
    } catch (_) {
      if (_disposed ||
          version != _requestVersion) {
        return;
      }

      _error = 'Gagal memuat laporan keuangan.';
      _isStale = _report != null;
    } finally {
      // Mengabaikan penyelesaian request lama.
      if (!_disposed &&
          version == _requestVersion) {
        _isLoading = false;

        _notify();
      }
    }
  }

  // Mengambil laporan harian.
  Future<void> loadDaily({
    DateTime? date,
  }) {
    return loadReport(
      query: FinancialReportQueryDto.daily(
        date: date,
      ),
    );
  }

  // Mengambil laporan mingguan.
  Future<void> loadWeekly({
    DateTime? date,
  }) {
    return loadReport(
      query: FinancialReportQueryDto.weekly(
        date: date,
      ),
    );
  }

  // Mengambil laporan bulanan.
  Future<void> loadMonthly({
    DateTime? date,
  }) {
    return loadReport(
      query: FinancialReportQueryDto.monthly(
        date: date,
      ),
    );
  }

  // Mengambil laporan berdasarkan rentang tanggal.
  Future<void> loadCustom({
    required DateTime startDate,
    required DateTime endDate,
  }) {
    return loadReport(
      query: FinancialReportQueryDto.custom(
        startDate: startDate,
        endDate: endDate,
      ),
    );
  }

  // Mengubah periode laporan.
  Future<void> selectPeriod(
    ReportApiPeriod newPeriod,
  ) {
    switch (newPeriod) {
      case ReportApiPeriod.daily:
        return loadDaily(
          date: selectedDate,
        );

      case ReportApiPeriod.weekly:
        return loadWeekly(
          date: selectedDate,
        );

      case ReportApiPeriod.monthly:
        return loadMonthly(
          date: selectedDate,
        );

      case ReportApiPeriod.custom:
        return loadCustom(
          startDate:
              _query.startDate ?? todayJakarta,
          endDate:
              _query.endDate ?? todayJakarta,
        );
    }
  }

  // Mengubah tanggal referensi laporan.
  Future<void> selectDate(DateTime date) {
    switch (period) {
      case ReportApiPeriod.daily:
        return loadDaily(date: date);

      case ReportApiPeriod.weekly:
        return loadWeekly(date: date);

      case ReportApiPeriod.monthly:
        return loadMonthly(date: date);

      case ReportApiPeriod.custom:
        return Future<void>.value();
    }
  }

  // Menghitung tanggal periode sebelumnya atau berikutnya.
  DateTime _shiftDate(int direction) {
    final date = selectedDate;

    switch (period) {
      case ReportApiPeriod.daily:
        return DateTime(
          date.year,
          date.month,
          date.day + direction,
        );

      case ReportApiPeriod.weekly:
        return DateTime(
          date.year,
          date.month,
          date.day - date.weekday + 1 +
              (direction * 7),
        );

      case ReportApiPeriod.monthly:
        return DateTime(
          date.year,
          date.month + direction,
          1,
        );

      case ReportApiPeriod.custom:
        return date;
    }
  }

  // Memeriksa akses periode berikutnya.
  bool get canGoNext {
    if (period == ReportApiPeriod.custom) {
      return false;
    }

    return !_shiftDate(1).isAfter(
      todayJakarta,
    );
  }

  bool get canGoPrevious =>
      period != ReportApiPeriod.custom;

  // Membuka periode sebelumnya.
  Future<void> previousPeriod() {
    if (!canGoPrevious) {
      return Future<void>.value();
    }

    return selectDate(
      _shiftDate(-1),
    );
  }

  // Membuka periode berikutnya.
  Future<void> nextPeriod() {
    if (!canGoNext) {
      return Future<void>.value();
    }

    return selectDate(
      _shiftDate(1),
    );
  }

  // Memperbarui laporan periode aktif.
  Future<void> refresh() {
    return loadReport();
  }

  // Mengembalikan laporan ke periode awal.
  Future<void> resetFilter() {
    return loadWeekly();
  }

  @override
  void dispose() {
    _disposed = true;

    _requestVersion++;

    _refreshTimer?.cancel();

    _cancelToken?.cancel(
      'Financial report provider disposed.',
    );

    // Melepaskan listener dari provider transaksi.
    for (final entry in _listeners.entries) {
      entry.key.removeListener(entry.value);
    }

    _listeners.clear();
    _report = null;

    super.dispose();
  }
}