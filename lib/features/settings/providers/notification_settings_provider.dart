import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';

import '../../auth/providers/auth_provider.dart';
import '../dto/notification_settings_dto.dart';
import '../repositories/notification_settings_repository.dart';

/// Pengelola pengaturan notifikasi pengguna.
class NotificationSettingsProvider extends ChangeNotifier {
  final NotificationSettingsRepository _repository;
  final AuthProvider _authProvider;
  final int? _userId;

  NotificationSettingsProvider({
    required this._repository,
    required this._authProvider,
  }) : _userId = _authProvider.userId;

  NotificationSettingsDto? _settings;
  NotificationSettingsDto? _draft;

  ApiException? _error;
  CancelToken? _cancelToken;

  bool _isLoading = false;
  bool _isSaving = false;
  bool _disposed = false;

  // Informasi pengaturan dan status operasi.
  NotificationSettingsDto? get settings => _settings;

  NotificationSettingsDto? get draft => _draft;

  bool get isLoading => _isLoading;

  bool get isSaving => _isSaving;

  bool get hasLoaded => _settings != null;

  bool get hasError => _error != null;

  String? get error => _error?.message;

  // Memastikan sesi pengguna masih aktif.
  bool get _sessionActive =>
      !_disposed &&
      _authProvider.isAuthenticated &&
      _authProvider.userId == _userId;

  bool get canEdit =>
      _sessionActive &&
      hasLoaded &&
      !_isLoading &&
      !_isSaving &&
      !_authProvider.isLoading;

  // Memeriksa perubahan yang belum disimpan.
  bool get hasChanges {
    final saved = _settings;
    final draft = _draft;

    if (saved == null || draft == null) {
      return false;
    }

    return saved.serviceReminderEnabled != draft.serviceReminderEnabled ||
        saved.remindBeforeDays != draft.remindBeforeDays;
  }

  bool get canSave => canEdit && hasChanges;

  // Mencegah notifikasi setelah provider ditutup.
  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  // Mengambil pengaturan dari backend.
  Future<void> loadSettings() async {
    if (!_sessionActive || _isLoading || _isSaving || hasChanges) {
      return;
    }

    final cancelToken = CancelToken();
    _cancelToken = cancelToken;

    _isLoading = true;
    _error = null;

    _notify();

    try {
      final result = await _repository.getSettings(cancelToken: cancelToken);

      if (!_sessionActive) return;

      _settings = result;
      _draft = result;
    } on ApiException catch (exception) {
      if (!_sessionActive || exception.isCancelled) {
        return;
      }

      _error = exception;
    } catch (_) {
      if (!_sessionActive) return;

      _error = const ApiException(
        message: 'Gagal memuat pengaturan notifikasi.',
        type: ApiErrorType.unknown,
      );
    } finally {
      _isLoading = false;
      _cancelToken = null;

      _notify();
    }
  }

  // Mengubah status pengingat servis.
  void setServiceReminderEnabled(bool value) {
    if (!canEdit || _draft == null) return;

    _draft = _draft!.copyWith(serviceReminderEnabled: value);

    _error = null;

    _notify();
  }

  // Mengubah interval pengingat.
  void setRemindBeforeDays(int value) {
    if (!canEdit || _draft == null || value < 0 || value > 30) {
      return;
    }

    _draft = _draft!.copyWith(remindBeforeDays: value);

    _error = null;

    _notify();
  }

  // Membatalkan perubahan yang belum tersimpan.
  void resetChanges() {
    if (!canEdit || _settings == null) return;

    _draft = _settings;
    _error = null;

    _notify();
  }

  // Menyimpan perubahan ke backend.
  Future<bool> saveSettings() async {
    final draft = _draft;

    if (!canSave || draft == null) {
      return false;
    }

    _isSaving = true;
    _error = null;

    _notify();

    try {
      final result = await _repository.updateSettings(settings: draft);

      if (!_sessionActive) return false;

      // Menggunakan response terbaru dari server.
      _settings = result;
      _draft = result;

      return true;
    } on ApiException catch (exception) {
      if (!_sessionActive) return false;

      _error = exception;

      return false;
    } catch (_) {
      if (!_sessionActive) return false;

      _error = const ApiException(
        message: 'Gagal menyimpan pengaturan notifikasi.',
        type: ApiErrorType.unknown,
      );

      return false;
    } finally {
      _isSaving = false;

      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;

    _cancelToken?.cancel();
    _cancelToken = null;

    super.dispose();
  }
}
