import 'dart:async';

import '../../features/dashboard/providers/dashboard_provider.dart';
import '../../features/service_reminder/providers/service_reminder_provider.dart';
import '../../features/vehicle/providers/vehicle_api_provider.dart';

/// Menyinkronkan perubahan kendaraan dengan modul terkait.
class VehicleServiceSynchronizer {
  final VehicleApiProvider _vehicleProvider;
  final ServiceReminderProvider _serviceProvider;
  final DashboardProvider _dashboardProvider;

  Timer? _refreshTimer;

  bool _wasSaving = false;
  bool _isRefreshing = false;
  bool _pendingRefresh = false;
  bool _disposed = false;

  VehicleServiceSynchronizer({
    required VehicleApiProvider vehicleProvider,
    required ServiceReminderProvider serviceProvider,
    required DashboardProvider dashboardProvider,
  }) : _vehicleProvider = vehicleProvider,
       _serviceProvider = serviceProvider,
       _dashboardProvider = dashboardProvider {
    // Memantau status perubahan kendaraan.
    _wasSaving = _vehicleProvider.isSaving;

    _vehicleProvider.addListener(_onVehicleChanged);
  }

  // Mendeteksi penyelesaian operasi kendaraan.
  void _onVehicleChanged() {
    if (_disposed) return;

    final isSaving = _vehicleProvider.isSaving;

    final mutationFinished = _wasSaving && !isSaving;

    _wasSaving = isSaving;

    if (mutationFinished) {
      _pendingRefresh = true;

      _scheduleRefresh();
    }
  }

  // Menggabungkan beberapa permintaan refresh.
  void _scheduleRefresh() {
    if (_disposed) return;

    _refreshTimer?.cancel();

    _refreshTimer = Timer(const Duration(milliseconds: 300), () {
      unawaited(_refreshRelatedData());
    });
  }

  // Menyegarkan modul yang berkaitan dengan kendaraan.
  Future<void> _refreshRelatedData() async {
    if (_disposed || !_pendingRefresh) return;

    if (_isRefreshing) return;

    // Menunggu operasi lain selesai.
    if (_vehicleProvider.isBusy || _serviceProvider.isBusy) {
      _scheduleRefresh();

      return;
    }

    _isRefreshing = true;
    _pendingRefresh = false;

    try {
      // Mengambil jadwal servis terbaru.
      await _serviceProvider.refresh();

      if (_disposed) return;

      // Memperbarui informasi Dashboard.
      await _dashboardProvider.refresh();
    } finally {
      _isRefreshing = false;

      // Menangani perubahan tambahan selama refresh.
      if (!_disposed && _pendingRefresh) {
        _scheduleRefresh();
      }
    }
  }

  // Menghentikan sinkronisasi ketika sesi berakhir.
  void dispose() {
    _disposed = true;

    _refreshTimer?.cancel();
    _refreshTimer = null;

    _vehicleProvider.removeListener(_onVehicleChanged);
  }
}
