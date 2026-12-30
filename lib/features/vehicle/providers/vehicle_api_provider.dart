import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';

import '../dto/vehicle_dto.dart';
import '../repositories/vehicle_api_repository.dart';

/// Mengelola data kendaraan dari backend RIDEON.
class VehicleApiProvider extends ChangeNotifier {
  final VehicleApiRepository repository;

  VehicleApiProvider({
    required this.repository,
  });

  // Membatalkan request ketika provider dihentikan.
  final CancelToken _cancelToken = CancelToken();

  List<VehicleDto> _vehicles = [];

  bool _isLoading = false;
  bool _isSaving = false;
  bool _hasLoaded = false;
  bool _disposed = false;
  bool _requiresRefresh = false;

  String? _error;

  Map<String, String> _fieldErrors = {};

  // Data kendaraan untuk halaman UI.
  List<VehicleDto> get vehicles =>
      List.unmodifiable(_vehicles);

  int get totalVehicles => _vehicles.length;

  bool get isEmpty => _vehicles.isEmpty;

  bool get isNotEmpty => _vehicles.isNotEmpty;

  // Status operasi kendaraan.
  bool get isLoading => _isLoading;

  bool get isSaving => _isSaving;

  bool get hasLoaded => _hasLoaded;

  bool get isBusy => _isLoading || _isSaving;

  bool get requiresRefresh => _requiresRefresh;

  bool get hasError => _error != null;

  String? get error => _error;

  Map<String, String> get fieldErrors =>
      Map.unmodifiable(_fieldErrors);

  // Memeriksa apakah operasi CRUD diizinkan.
  bool get canEdit =>
      _hasLoaded &&
      !_isLoading &&
      !_isSaving &&
      !_requiresRefresh &&
      !_disposed;

  bool get canCreate => canEdit;

  bool get canDelete => canEdit;

  // Mengambil pesan validasi berdasarkan field.
  String? fieldError(String field) {
    return _fieldErrors[field];
  }

  // Mencari kendaraan berdasarkan ID backend.
  VehicleDto? findById(int id) {
    for (final vehicle in _vehicles) {
      if (vehicle.id == id) {
        return vehicle;
      }
    }

    return null;
  }

  // Memastikan provider masih aktif.
  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  // Membersihkan pesan kesalahan.
  void clearError() {
    if (_disposed || isBusy) return;

    _error = null;
    _fieldErrors = {};

    _notify();
  }

  // Menangani kesalahan dari REST API.
  void _handleApiError(
    ApiException exception, {
    required bool isMutation,
  }) {
    if (_disposed || exception.isCancelled) {
      return;
    }

    _fieldErrors = {};

    // Mengambil pesan validasi dari Laravel.
    final errors = exception.errors;

    if (errors != null) {
      for (final field in errors.keys) {
        final message = exception.firstFieldError(field);

        if (message != null) {
          _fieldErrors[field] = message;
        }
      }
    }

    _error = _fieldErrors.isNotEmpty
        ? _fieldErrors.values.first
        : exception.message;

    // Memuat ulang jika hasil perubahan belum dapat dipastikan.
    if (isMutation &&
        (exception.isNetworkError ||
            exception.isTimeout ||
            exception.isServerError ||
            exception.isNotFound ||
            exception.type == ApiErrorType.invalidResponse ||
            exception.type == ApiErrorType.unknown)) {
      _requiresRefresh = true;

      _error =
          'Status perubahan belum dapat dipastikan. '
          'Muat ulang daftar kendaraan sebelum melanjutkan.';
    }
  }

  // Mengambil seluruh kendaraan dari backend.
  Future<void> loadVehicles() async {
    if (_disposed || _isLoading || _isSaving) {
      return;
    }

    _isLoading = true;
    _error = null;
    _fieldErrors = {};

    _notify();

    try {
      final result = await repository.getAll(
        cancelToken: _cancelToken,
      );

      if (_disposed) return;

      _vehicles = result;
      _hasLoaded = true;
      _requiresRefresh = false;
    } on ApiException catch (exception) {
      _handleApiError(
        exception,
        isMutation: false,
      );
    } catch (_) {
      if (!_disposed) {
        _error = 'Gagal memuat data kendaraan.';
      }
    } finally {
      _isLoading = false;

      _notify();
    }
  }

  // Memuat ulang data kendaraan.
  Future<void> refresh() {
    return loadVehicles();
  }

  // Memvalidasi informasi kendaraan sebelum disimpan.
  bool _validateRequest(VehicleRequestDto request) {
    _fieldErrors = request.validate();

    if (_fieldErrors.isNotEmpty) {
      _error = _fieldErrors.values.first;

      _notify();

      return false;
    }

    _error = null;

    return true;
  }

  // Menjalankan operasi perubahan data kendaraan.
  Future<bool> _mutate(
    Future<void> Function() action,
  ) async {
    if (!canEdit) return false;

    _isSaving = true;
    _error = null;
    _fieldErrors = {};

    _notify();

    try {
      await action();

      return !_disposed;
    } on ApiException catch (exception) {
      _handleApiError(
        exception,
        isMutation: true,
      );

      return false;
    } catch (_) {
      if (!_disposed) {
        _requiresRefresh = true;

        _error =
            'Perubahan kendaraan belum dapat dipastikan. '
            'Silakan muat ulang data.';
      }

      return false;
    } finally {
      _isSaving = false;

      _notify();
    }
  }

  // Menambahkan kendaraan baru.
  Future<bool> addVehicle(
    VehicleRequestDto request,
  ) async {
    if (!canCreate) return false;

    if (!_validateRequest(request)) {
      return false;
    }

    return _mutate(() async {
      final created = await repository.create(
        request,
        cancelToken: _cancelToken,
      );

      if (_disposed) return;

      // Menggunakan ID dan data hasil response backend.
      _vehicles = [
        created,
        ..._vehicles.where(
          (vehicle) => vehicle.id != created.id,
        ),
      ];
    });
  }

  // Memperbarui kendaraan berdasarkan ID.
  Future<bool> updateVehicle(
    int id,
    VehicleRequestDto request,
  ) async {
    if (!canEdit) return false;

    if (findById(id) == null) {
      _requiresRefresh = true;
      _error = 'Kendaraan tidak ditemukan. Muat ulang data.';

      _notify();

      return false;
    }

    if (!_validateRequest(request)) {
      return false;
    }

    return _mutate(() async {
      final updated = await repository.update(
        id,
        request,
        cancelToken: _cancelToken,
      );

      if (_disposed) return;

      if (updated.id != id) {
        throw ApiException.invalidResponse();
      }

      // Mengganti data lama dengan response terbaru.
      _vehicles = _vehicles.map((vehicle) {
        return vehicle.id == id ? updated : vehicle;
      }).toList();
    });
  }

  // Menghapus kendaraan berdasarkan ID.
  Future<bool> deleteVehicle(int id) async {
    if (!canDelete) return false;

    if (findById(id) == null) {
      _requiresRefresh = true;
      _error = 'Kendaraan tidak ditemukan. Muat ulang data.';

      _notify();

      return false;
    }

    return _mutate(() async {
      await repository.delete(
        id,
        cancelToken: _cancelToken,
      );

      if (_disposed) return;

      // Menghapus kendaraan setelah backend berhasil.
      _vehicles = _vehicles.where((vehicle) {
        return vehicle.id != id;
      }).toList();
    });
  }

  @override
  void dispose() {
    _disposed = true;

    // Menghentikan request saat sesi pengguna berakhir.
    if (!_cancelToken.isCancelled) {
      _cancelToken.cancel(
        'Vehicle provider disposed.',
      );
    }

    super.dispose();
  }
}