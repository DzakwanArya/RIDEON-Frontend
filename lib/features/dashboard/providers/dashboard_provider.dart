import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';

import '../../income/providers/income_provider.dart';
import '../../expense/providers/expense_provider.dart';
import '../../service_reminder/providers/service_reminder_provider.dart';

import '../dto/dashboard_dto.dart';
import '../repositories/dashboard_repository.dart';

/// Mengelola ringkasan Dashboard dari backend.
class DashboardProvider extends ChangeNotifier {
  final DashboardRepository repository;

  DashboardProvider({
    required this.repository,
    IncomeProvider? incomeProvider,
    ExpenseProvider? expenseProvider,
    ServiceReminderProvider? serviceProvider,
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

    // Memantau perubahan jadwal servis.
    if (serviceProvider != null) {
      _watchSource(
        serviceProvider,
        () => serviceProvider.isSaving,
      );
    }
  }

  final Map<ChangeNotifier, VoidCallback> _listeners = {};

  DashboardDto? _dashboard;

  DashboardQueryDto _query =
      const DashboardQueryDto();

  CancelToken? _cancelToken;

  Timer? _refreshTimer;

  int _requestVersion = 0;

  bool _isLoading = false;
  bool _disposed = false;
  bool _isStale = false;

  String? _error;

  // Data Dashboard dari backend.
  DashboardDto? get dashboard => _dashboard;

  DashboardQueryDto get query => _query;

  bool get hasLoaded => _dashboard != null;

  bool get isLoading => _isLoading;

  bool get isStale => _isStale;

  bool get hasError => _error != null;

  String? get error => _error;

  // Ringkasan nominal untuk tampilan.
  num? get totalOrderIncome =>
      _dashboard?.totalOrderIncome.rupiah;

  num? get totalTip =>
      _dashboard?.totalTip.rupiah;

  num? get totalIncome =>
      _dashboard?.totalIncome.rupiah;

  num? get totalExpense =>
      _dashboard?.totalExpense.rupiah;

  num? get netIncome =>
      _dashboard?.netIncome.rupiah;

  double? get profitMargin =>
      _dashboard?.profitMargin;

  bool get hasNextService =>
      _dashboard?.hasNextService ?? false;

  bool get hasRecentTransactions =>
      _dashboard?.hasRecentTransactions ?? false;

  // Memperbarui listener selama provider aktif.
  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  // Memantau penyelesaian perubahan data.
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

  // Menjadwalkan refresh setelah perubahan transaksi.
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

  // Mengambil informasi Dashboard.
  Future<void> loadDashboard({
    DashboardQueryDto? query,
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
          'Filter Dashboard tidak valid.';

      _notify();

      return;
    }

    final queryChanged = !mapEquals(
      parameters,
      _query.toQueryParameters(),
    );

    _refreshTimer?.cancel();

    // Membatalkan request sebelumnya.
    _cancelToken?.cancel(
      'Request Dashboard diperbarui.',
    );

    final cancelToken = CancelToken();

    _cancelToken = cancelToken;

    final version = ++_requestVersion;

    _query = requestedQuery;
    _isLoading = true;
    _error = null;

    // Menghapus data periode lama ketika filter berubah.
    if (queryChanged) {
      _dashboard = null;
      _isStale = false;
    } else {
      _isStale = _dashboard != null;
    }

    _notify();

    try {
      final result = await repository.getDashboard(
        query: requestedQuery,
        cancelToken: cancelToken,
      );

      if (_disposed ||
          version != _requestVersion) {
        return;
      }

      _dashboard = result;
      _isStale = false;
    } on ApiException catch (exception) {
      if (_disposed ||
          version != _requestVersion ||
          exception.isCancelled) {
        return;
      }

      _error = exception.message;
      _isStale = _dashboard != null;
    } catch (_) {
      if (_disposed ||
          version != _requestVersion) {
        return;
      }

      _error = 'Gagal memuat ringkasan Dashboard.';
      _isStale = _dashboard != null;
    } finally {
      // Mencegah request lama mengubah status request baru.
      if (!_disposed &&
          version == _requestVersion) {
        _isLoading = false;

        _notify();
      }
    }
  }

  // Mengambil ringkasan hari ini berdasarkan WIB.
  Future<void> loadToday() {
    return loadDashboard(
      query: DashboardQueryDto.today(),
    );
  }

  // Mengambil ringkasan berdasarkan rentang tanggal.
  Future<void> loadRange({
    required DateTime startDate,
    required DateTime endDate,
  }) {
    return loadDashboard(
      query: DashboardQueryDto(
        startDate: startDate,
        endDate: endDate,
      ),
    );
  }

  // Memperbarui Dashboard menggunakan filter aktif.
  Future<void> refresh() {
    return loadDashboard();
  }

  // Mengembalikan Dashboard ke periode default.
  Future<void> resetFilter() {
    return loadDashboard(
      query: const DashboardQueryDto(),
    );
  }

  @override
  void dispose() {
    _disposed = true;

    _requestVersion++;

    _refreshTimer?.cancel();

    _cancelToken?.cancel(
      'Dashboard provider disposed.',
    );

    // Melepaskan listener dari provider lain.
    for (final entry in _listeners.entries) {
      entry.key.removeListener(entry.value);
    }

    _listeners.clear();
    _dashboard = null;

    super.dispose();
  }
}