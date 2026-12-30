import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';

import '../dto/service_history_dto.dart';
import '../dto/service_reminder_dto.dart';

import '../repositories/service_reminder_repository.dart';

/// Mengelola jadwal dan riwayat servis pengguna.
class ServiceReminderProvider extends ChangeNotifier {
  final ServiceReminderRepository repository;

  ServiceReminderProvider({
    required this.repository,
  });

  final CancelToken _cancelToken = CancelToken();

  List<ServiceReminderDto> _reminders = [];

  bool _isLoading = false;
  bool _isSaving = false;
  bool _hasLoaded = false;
  bool _disposed = false;
  bool _requiresRefresh = false;

  String? _error;

  Map<String, String> _fieldErrors = {};

  // Daftar jadwal servis.
  List<ServiceReminderDto> get reminders =>
      List.unmodifiable(_reminders);

  int get totalReminders => _reminders.length;

  bool get isEmpty => _reminders.isEmpty;

  bool get isNotEmpty => _reminders.isNotEmpty;

  // Status proses provider.
  bool get isLoading => _isLoading;

  bool get isSaving => _isSaving;

  bool get hasLoaded => _hasLoaded;

  bool get isBusy => _isLoading || _isSaving;

  bool get requiresRefresh => _requiresRefresh;

  bool get hasError => _error != null;

  String? get error => _error;

  Map<String, String> get fieldErrors =>
      Map.unmodifiable(_fieldErrors);

  // Memeriksa izin perubahan data.
  bool get canEdit =>
      _hasLoaded &&
      !_isLoading &&
      !_isSaving &&
      !_requiresRefresh &&
      !_disposed;

  bool get canCreate => canEdit;

  bool get canDelete => canEdit;

  // Menghitung jumlah jadwal berdasarkan status backend.
  int get upcomingCount =>
      _reminders.where((item) {
        return item.isUpcoming;
      }).length;

  int get dueSoonCount =>
      _reminders.where((item) {
        return item.isDueSoon;
      }).length;

  int get dueTodayCount =>
      _reminders.where((item) {
        return item.isDueToday;
      }).length;

  int get overdueCount =>
      _reminders.where((item) {
        return item.isOverdue;
      }).length;

  int get attentionCount =>
      dueSoonCount + dueTodayCount + overdueCount;

  // Mengambil tanggal hari ini berdasarkan WIB.
  DateTime get _todayJakarta {
    final now = DateTime.now()
        .toUtc()
        .add(const Duration(hours: 7));

    return DateTime.utc(
      now.year,
      now.month,
      now.day,
    );
  }

  // Mengubah tanggal menjadi tanggal kalender.
  DateTime _dateOnly(DateTime date) {
    return DateTime.utc(
      date.year,
      date.month,
      date.day,
    );
  }

  // Mencari pengingat berdasarkan ID backend.
  ServiceReminderDto? findById(int id) {
    for (final reminder in _reminders) {
      if (reminder.id == id) {
        return reminder;
      }
    }

    return null;
  }

  // Mengambil jadwal milik kendaraan tertentu.
  List<ServiceReminderDto> remindersForVehicle(
    int? vehicleId,
  ) {
    if (vehicleId == null) {
      return reminders;
    }

    return List<ServiceReminderDto>.unmodifiable(
      _reminders.where((item) {
        return item.vehicleId == vehicleId;
      }),
    );
  }

  // Mengambil jadwal yang paling membutuhkan perhatian.
  ServiceReminderDto? get mostUrgentReminder {
    if (!_hasLoaded || _reminders.isEmpty) {
      return null;
    }

    return _reminders.first;
  }

  // Mengurutkan jadwal terdekat untuk tampilan UI.
  List<ServiceReminderDto> _sortReminders(
    Iterable<ServiceReminderDto> items,
  ) {
    final result = items.toList();

    result.sort((a, b) {
      final dateComparison =
          a.nextServiceDate.compareTo(
        b.nextServiceDate,
      );

      if (dateComparison != 0) {
        return dateComparison;
      }

      return b.id.compareTo(a.id);
    });

    return result;
  }

  // Memperbarui listener selama provider aktif.
  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  // Mengambil pesan kesalahan pada input.
  String? fieldError(String field) {
    return _fieldErrors[field];
  }

  // Membersihkan pesan kesalahan.
  void clearError() {
    if (_disposed || isBusy) {
      return;
    }

    _error = null;
    _fieldErrors = {};

    _notify();
  }

  // Menyimpan pesan kesalahan validasi.
  bool _setValidationErrors(
    Map<String, String> errors,
  ) {
    _fieldErrors = errors;

    if (errors.isEmpty) {
      _error = null;

      return true;
    }

    _error = errors.values.first;

    _notify();

    return false;
  }

  // Memvalidasi request jadwal servis.
  bool _validateReminder(
    ServiceReminderRequestDto request,
  ) {
    final errors = <String, String>{};

    if (request.vehicleId <= 0) {
      errors['vehicle_id'] =
          'Pilih kendaraan terlebih dahulu.';
    }

    final serviceType =
        request.serviceType.trim();

    if (serviceType.isEmpty) {
      errors['service_type'] =
          'Jenis servis wajib diisi.';
    } else if (serviceType.runes.length > 100) {
      errors['service_type'] =
          'Jenis servis maksimal 100 karakter.';
    }

    if (_dateOnly(request.lastServiceDate)
        .isAfter(_todayJakarta)) {
      errors['last_service_date'] =
          'Tanggal servis tidak boleh melebihi hari ini.';
    }

    if (request.intervalMonths < 1 ||
        request.intervalMonths > 60) {
      errors['interval_months'] =
          'Interval servis harus antara 1–60 bulan.';
    }

    final notes = request.notes?.trim() ?? '';

    if (notes.runes.length > 1000) {
      errors['notes'] =
          'Catatan maksimal 1.000 karakter.';
    }

    return _setValidationErrors(errors);
  }

  // Memvalidasi tanggal penyelesaian servis.
  bool _validateCompletion(
    ServiceReminderDto reminder,
    CompleteServiceRequestDto request,
  ) {
    final errors = <String, String>{};

    final serviceDate = _dateOnly(
      request.serviceDate,
    );

    final lastServiceDate = _dateOnly(
      reminder.lastServiceDate,
    );

    if (serviceDate.isBefore(lastServiceDate)) {
      errors['service_date'] =
          'Tanggal servis tidak boleh lebih awal '
          'dari servis terakhir.';
    } else if (serviceDate.isAfter(_todayJakarta)) {
      errors['service_date'] =
          'Tanggal servis tidak boleh melebihi hari ini.';
    }

    final notes = request.notes?.trim() ?? '';

    if (notes.runes.length > 1000) {
      errors['notes'] =
          'Catatan maksimal 1.000 karakter.';
    }

    return _setValidationErrors(errors);
  }

  // Menangani kesalahan REST API.
  void _handleApiError(
    ApiException exception, {
    required bool isMutation,
  }) {
    if (_disposed || exception.isCancelled) {
      return;
    }

    _fieldErrors = {};

    final errors = exception.errors;

    if (errors != null) {
      for (final field in errors.keys) {
        final message =
            exception.firstFieldError(field);

        if (message != null) {
          _fieldErrors[field] = message;
        }
      }
    }

    _error = _fieldErrors.isNotEmpty
        ? _fieldErrors.values.first
        : exception.message;

    // Mencegah pengulangan perubahan yang belum pasti.
    if (isMutation &&
        (exception.isNetworkError ||
            exception.isTimeout ||
            exception.isServerError ||
            exception.isNotFound ||
            exception.type ==
                ApiErrorType.invalidResponse ||
            exception.type ==
                ApiErrorType.unknown)) {
      _requiresRefresh = true;

      _error =
          'Status perubahan belum dapat dipastikan. '
          'Muat ulang jadwal servis sebelum melanjutkan.';
    }
  }

  // Mengambil seluruh jadwal dari backend.
  Future<void> loadReminders() async {
    if (_disposed || isBusy) {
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

      _reminders = _sortReminders(result);
      _hasLoaded = true;
      _requiresRefresh = false;
    } on ApiException catch (exception) {
      _handleApiError(
        exception,
        isMutation: false,
      );
    } catch (_) {
      if (!_disposed) {
        _error = 'Gagal memuat jadwal servis.';
      }
    } finally {
      _isLoading = false;

      _notify();
    }
  }

  // Memperbarui daftar jadwal servis.
  Future<void> refresh() {
    return loadReminders();
  }

  // Menjalankan perubahan data servis.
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
            'Perubahan jadwal belum dapat dipastikan. '
            'Silakan muat ulang data.';
      }

      return false;
    } finally {
      _isSaving = false;

      _notify();
    }
  }

  // Menangani jadwal yang tidak ditemukan.
  bool _handleMissingReminder() {
    _requiresRefresh = true;
    _error =
        'Jadwal servis tidak ditemukan. Muat ulang data.';

    _notify();

    return false;
  }

  // Menambahkan jadwal servis baru.
  Future<bool> addReminder(
    ServiceReminderRequestDto request,
  ) async {
    if (!canCreate) return false;

    if (!_validateReminder(request)) {
      return false;
    }

    return _mutate(() async {
      final created = await repository.create(
        request,
        cancelToken: _cancelToken,
      );

      if (_disposed) return;

      if (created.vehicleId != request.vehicleId) {
        throw ApiException.invalidResponse();
      }

      _reminders = _sortReminders([
        created,
        ..._reminders.where(
          (item) => item.id != created.id,
        ),
      ]);
    });
  }

  // Memperbarui jadwal servis.
  Future<bool> updateReminder(
    int id,
    ServiceReminderRequestDto request,
  ) async {
    if (!canEdit) return false;

    if (findById(id) == null) {
      return _handleMissingReminder();
    }

    if (!_validateReminder(request)) {
      return false;
    }

    return _mutate(() async {
      final updated = await repository.update(
        id,
        request,
        cancelToken: _cancelToken,
      );

      if (_disposed) return;

      if (updated.id != id ||
          updated.vehicleId != request.vehicleId) {
        throw ApiException.invalidResponse();
      }

      _reminders = _sortReminders(
        _reminders.map((item) {
          return item.id == id ? updated : item;
        }),
      );
    });
  }

  // Menghapus pengingat servis.
  Future<bool> deleteReminder(int id) async {
    if (!canDelete) return false;

    if (findById(id) == null) {
      return _handleMissingReminder();
    }

    return _mutate(() async {
      await repository.delete(
        id,
        cancelToken: _cancelToken,
      );

      if (_disposed) return;

      _reminders = _reminders.where((item) {
        return item.id != id;
      }).toList();
    });
  }

  // Menyelesaikan servis kendaraan.
  Future<bool> completeService(
    int id,
    CompleteServiceRequestDto request,
  ) async {
    if (!canEdit) return false;

    final reminder = findById(id);

    if (reminder == null) {
      return _handleMissingReminder();
    }

    if (!_validateCompletion(reminder, request)) {
      return false;
    }

    return _mutate(() async {
      final updated = await repository.complete(
        id,
        request,
        cancelToken: _cancelToken,
      );

      if (_disposed) return;

      if (updated.id != id ||
          updated.vehicleId != reminder.vehicleId) {
        throw ApiException.invalidResponse();
      }

      // Menggunakan jadwal terbaru dari backend.
      _reminders = _sortReminders(
        _reminders.map((item) {
          return item.id == id ? updated : item;
        }),
      );
    });
  }

  // Mengambil riwayat langsung dari backend.
  Future<List<ServiceHistoryDto>> loadHistory(
    int reminderId,
  ) async {
    if (_disposed) {
      throw StateError(
        'Service reminder provider tidak aktif.',
      );
    }

    final history = await repository.getHistory(
      reminderId,
      cancelToken: _cancelToken,
    );

    if (_disposed) {
      throw StateError(
        'Service reminder provider tidak aktif.',
      );
    }

    return history;
  }

  @override
  void dispose() {
    _disposed = true;

    // Menghentikan request ketika sesi berakhir.
    if (!_cancelToken.isCancelled) {
      _cancelToken.cancel(
        'Service reminder provider disposed.',
      );
    }

    super.dispose();
  }
}