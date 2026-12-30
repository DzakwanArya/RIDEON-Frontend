import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/storage/secure_storage_service.dart';

import '../dto/auth_dto.dart';
import '../models/auth_status.dart';
import '../repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository;
  final SecureStorageService _storage;

  AuthProvider({required this._repository, required this._storage});

  AuthStatus _status = AuthStatus.initial;

  UserDto? _user;
  ApiException? _error;

  bool _isLoading = false;
  bool _disposed = false;

  String? _activeToken;
  String? _pendingUnauthorizedToken;

  Timer? _expirationTimer;

  // Informasi status autentikasi.
  AuthStatus get status => _status;

  UserDto? get user => _user;

  bool get isLoading => _isLoading;

  bool get isAuthenticated =>
      _status == AuthStatus.authenticated &&
      _user != null &&
      _activeToken != null;

  bool get isInitialized =>
      _status != AuthStatus.initial &&
      _status != AuthStatus.checking &&
      _status != AuthStatus.failure;

  bool get hasError => _error != null;

  String? get error => _error?.message;

  int? get retryAfterSeconds => _error?.retryAfterSeconds;

  // Informasi pengguna aktif.
  int? get userId => _user?.id;

  String get userName => _user?.name ?? '';

  String get userEmail => _user?.email ?? '';

  // Mengambil pesan validasi backend.
  String? fieldError(String field) {
    return _error?.firstFieldError(field);
  }

  // Mencegah notifikasi setelah provider ditutup.
  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  // Menyelesaikan operasi dan memproses sesi tidak valid.
  Future<void> _finishOperation() async {
    final pendingToken = _pendingUnauthorizedToken;

    _pendingUnauthorizedToken = null;

    try {
      if (!_disposed &&
          pendingToken != null &&
          isAuthenticated &&
          pendingToken == _activeToken) {
        await _invalidateCurrentSession();
      }
    } finally {
      _isLoading = false;

      _notify();
    }
  }

  // Memulihkan sesi saat aplikasi dibuka.
  Future<void> initialize() async {
    await Future<void>.delayed(Duration.zero);

    if (_isLoading || isInitialized || _disposed) {
      return;
    }

    _isLoading = true;
    _status = AuthStatus.checking;
    _error = null;

    _notify();

    try {
      final restoredUser = await _repository.restoreSession();

      if (restoredUser == null) {
        _resetSession();
      } else {
        await _activateSession(restoredUser);
      }
    } catch (exception) {
      _status = AuthStatus.failure;
      _error = _resolveError(exception);

      throw _error!;
    } finally {
      await _finishOperation();
    }
  }

  // Menjalankan login melalui backend.
  Future<bool> login({required String email, required String password}) async {
    if (_isLoading || isAuthenticated || _disposed) {
      return false;
    }

    _isLoading = true;
    _error = null;

    _notify();

    try {
      final authenticatedUser = await _repository.login(
        email: email,
        password: password,
      );

      await _activateSession(authenticatedUser);

      return isAuthenticated;
    } catch (exception) {
      _resetSession();

      final apiError = _resolveError(exception);

      _error = apiError.isUnauthorized
          ? const ApiException(
              message: 'Email atau password tidak sesuai.',
              statusCode: 401,
              type: ApiErrorType.unauthorized,
            )
          : apiError;

      return false;
    } finally {
      await _finishOperation();
    }
  }

  // Mendaftarkan akun pengguna baru.
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    if (_isLoading || isAuthenticated || _disposed) {
      return false;
    }

    _isLoading = true;
    _error = null;

    _notify();

    try {
      final registeredUser = await _repository.register(
        name: name,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );

      await _activateSession(registeredUser);

      return isAuthenticated;
    } catch (exception) {
      _resetSession();

      _error = _resolveError(exception);

      return false;
    } finally {
      await _finishOperation();
    }
  }

  // Mengaktifkan sesi autentikasi.
  Future<void> _activateSession(UserDto user) async {
    final token = await _storage.getToken();

    final expiresAt = await _storage.getTokenExpiration();

    if (_disposed) return;

    if (token == null || token.isEmpty) {
      throw const ApiException(
        message: 'Access token tidak tersedia.',
        type: ApiErrorType.invalidResponse,
      );
    }

    // Memeriksa masa berlaku token.
    if (await _storage.isTokenExpired()) {
      await _repository.clearSession();

      _resetSession();

      _error = const ApiException(
        message: 'Sesi telah berakhir. Silakan masuk kembali.',
        statusCode: 401,
        type: ApiErrorType.unauthorized,
      );

      return;
    }

    if (_disposed) return;

    _activeToken = token;
    _user = user;
    _status = AuthStatus.authenticated;
    _error = null;

    _scheduleExpiration(expiresAt);
  }

  // Memperbarui informasi akun dari backend.
  Future<bool> refreshUser() async {
    if (!isAuthenticated || _isLoading || _disposed) {
      return false;
    }

    _isLoading = true;
    _error = null;

    _notify();

    try {
      final refreshedUser = await _repository.getCurrentUser();

      // Memastikan identitas pengguna tidak berubah.
      if (refreshedUser.id != _user?.id) {
        await _invalidateCurrentSession();

        return false;
      }

      await _activateSession(refreshedUser);

      return isAuthenticated && _pendingUnauthorizedToken != _activeToken;
    } catch (exception) {
      final apiError = _resolveError(exception);

      if (apiError.isUnauthorized) {
        await _invalidateCurrentSession();
      } else {
        _error = apiError;
      }

      return false;
    } finally {
      await _finishOperation();
    }
  }

  // Mengubah password dan mengakhiri sesi.
  Future<bool> changePassword({
    required Future<void> Function() request,
  }) async {
    if (_disposed || _isLoading || !isAuthenticated) {
      return false;
    }

    _isLoading = true;
    _error = null;

    _notify();

    try {
      // Mengirim perubahan password.
      await request();

      // Backend mencabut seluruh token pengguna.
      _resetSession();

      try {
        await _repository.clearSession();
      } catch (_) {
        _error = const ApiException(
          message:
              'Password berhasil diubah, tetapi '
              'token lokal gagal dihapus.',
          type: ApiErrorType.security,
        );
      }

      return true;
    } catch (exception) {
      final apiError = _resolveError(exception);

      if (apiError.isUnauthorized) {
        await _invalidateCurrentSession();
      } else if (apiError.isNetworkError ||
          apiError.isTimeout ||
          apiError.isServerError ||
          apiError.type == ApiErrorType.invalidResponse ||
          apiError.type == ApiErrorType.unknown) {
        // Mengakhiri sesi jika hasil perubahan belum pasti.
        await _invalidateCurrentSession(
          message:
              'Status perubahan password belum '
              'dapat dipastikan. Silakan login kembali.',
        );
      } else {
        _error = apiError;
      }

      return false;
    } finally {
      await _finishOperation();
    }
  }

  // Menjadwalkan waktu kedaluwarsa token.
  void _scheduleExpiration(DateTime? expiresAt) {
    _expirationTimer?.cancel();

    final token = _activeToken;

    if (expiresAt == null || token == null || _disposed) {
      return;
    }

    final duration = expiresAt.difference(DateTime.now().toUtc());

    _expirationTimer = Timer(
      duration.isNegative ? Duration.zero : duration,
      () => _expireToken(token),
    );
  }

  // Mengakhiri sesi ketika token kedaluwarsa.
  void _expireToken(String token) {
    if (_disposed || token != _activeToken) {
      return;
    }

    unawaited(invalidateSession(expectedToken: token));
  }

  // Menangani HTTP 401 dari interceptor.
  Future<void> handleUnauthorized(String requestToken) async {
    if (_disposed || !isAuthenticated || requestToken != _activeToken) {
      return;
    }

    await invalidateSession(expectedToken: requestToken);
  }

  // Menghapus sesi yang tidak lagi valid.
  Future<void> invalidateSession({String? expectedToken}) async {
    if (_disposed || !isAuthenticated) {
      return;
    }

    if (expectedToken != null && expectedToken != _activeToken) {
      return;
    }

    // Menunda invalidasi sampai operasi aktif selesai.
    if (_isLoading) {
      _pendingUnauthorizedToken = _activeToken;

      return;
    }

    _isLoading = true;

    try {
      await _invalidateCurrentSession();
    } finally {
      await _finishOperation();
    }
  }

  // Menghapus token dan identitas pengguna aktif.
  Future<void> _invalidateCurrentSession({
    String message = 'Sesi telah berakhir. Silakan masuk kembali.',
  }) async {
    _resetSession();

    try {
      await _repository.clearSession();

      _error = ApiException(
        message: message,
        statusCode: 401,
        type: ApiErrorType.unauthorized,
      );
    } catch (_) {
      _error = const ApiException(
        message: 'Sesi berakhir. Gagal menghapus token lokal.',
        type: ApiErrorType.security,
      );
    }
  }

  // Menjalankan logout melalui backend.
  Future<bool> logout() async {
    if (_isLoading || !isAuthenticated || _disposed) {
      return false;
    }

    _isLoading = true;
    _error = null;

    _notify();

    try {
      await _repository.logout();

      _resetSession();

      return true;
    } catch (exception) {
      final apiError = _resolveError(exception);

      if (apiError.isUnauthorized) {
        await _invalidateCurrentSession();

        return true;
      }

      _error = apiError;

      return false;
    } finally {
      await _finishOperation();
    }
  }

  // Mengembalikan status autentikasi.
  void _resetSession() {
    _expirationTimer?.cancel();
    _expirationTimer = null;

    _activeToken = null;
    _pendingUnauthorizedToken = null;

    _user = null;
    _status = AuthStatus.unauthenticated;
    _error = null;
  }

  // Mengubah exception menjadi pesan yang aman.
  ApiException _resolveError(Object exception) {
    if (exception is ApiException) {
      return exception;
    }

    return const ApiException(
      message: 'Terjadi kesalahan. Silakan coba lagi.',
      type: ApiErrorType.unknown,
    );
  }

  // Membersihkan pesan error.
  void clearError() {
    if (_error == null) return;

    _error = null;

    if (!_disposed) {
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;

    _expirationTimer?.cancel();
    _expirationTimer = null;

    _activeToken = null;
    _pendingUnauthorizedToken = null;

    super.dispose();
  }
}
