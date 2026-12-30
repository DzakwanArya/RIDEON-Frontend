import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../../auth/providers/auth_provider.dart';
import '../dto/profile_dto.dart';
import '../models/profile_model.dart';
import '../repositories/profile_api_repository.dart';

/// Pengelola profil pengguna melalui backend.
class ProfileProvider extends ChangeNotifier {
  final ProfileApiRepository _repository;
  final AuthProvider _authProvider;
  final int? _userId;

  ProfileProvider({
    required this._repository,
    required AuthProvider authProvider,
  }) : _authProvider = authProvider,
       _userId = authProvider.userId {
    final user = authProvider.user;

    if (user != null) {
      _profile = _mapProfile(user);
    }
  }

  ProfileModel _profile = ProfileModel.empty;

  bool _isLoading = false;
  bool _isSaving = false;
  bool _hasLoaded = false;
  bool _disposed = false;

  ApiException? _error;
  CancelToken? _loadCancelToken;

  // Informasi profil dan status operasi.
  ProfileModel get profile => _profile;

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get hasLoaded => _hasLoaded;
  bool get hasError => _error != null;

  String? get error => _error?.message;

  // Memastikan operasi berasal dari pengguna aktif.
  bool get _sessionActive =>
      !_disposed &&
      _authProvider.isAuthenticated &&
      _authProvider.userId == _userId;

  bool get canEdit =>
      _sessionActive &&
      _hasLoaded &&
      !_isLoading &&
      !_isSaving &&
      !_authProvider.isLoading;

  // Mengambil pesan validasi backend.
  String? fieldError(String field) {
    return _error?.firstFieldError(field);
  }

  // Menjaga kompatibilitas model dengan UI lama.
  ProfileModel _mapProfile(ProfileDto dto) {
    return ProfileModel(name: dto.name, email: dto.email);
  }

  // Mencegah notifikasi setelah provider ditutup.
  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  // Memvalidasi kepemilikan response profil.
  void _validateIdentity(ProfileDto dto) {
    if (dto.id != _userId) {
      throw ApiException.invalidResponse();
    }
  }

  // Memuat profil pengguna dari backend.
  Future<void> loadProfile() async {
    if (!_sessionActive || _isLoading || _isSaving) {
      return;
    }

    final cancelToken = CancelToken();
    _loadCancelToken = cancelToken;

    _isLoading = true;
    _error = null;

    _notify();

    try {
      final result = await _repository.getProfile(cancelToken: cancelToken);

      if (!_sessionActive) return;

      _validateIdentity(result);

      _profile = _mapProfile(result);
      _hasLoaded = true;
    } on ApiException catch (exception) {
      if (!_sessionActive || exception.isCancelled) {
        return;
      }

      _error = exception;
    } catch (_) {
      if (!_sessionActive) return;

      _error = const ApiException(
        message: 'Gagal memuat profil pengguna.',
        type: ApiErrorType.unknown,
      );
    } finally {
      _isLoading = false;
      _loadCancelToken = null;
      _notify();
    }
  }

  // Menyimpan perubahan nama melalui backend.
  Future<bool> updateProfile(ProfileModel updatedProfile) async {
    if (!canEdit) return false;

    _error = null;

    final name = updatedProfile.name.trim();

    if (name.isEmpty || name.runes.length > 100) {
      _error = const ApiException(
        message: 'Nama harus terdiri dari 1–100 karakter.',
        type: ApiErrorType.validation,
      );

      _notify();

      return false;
    }

    // Email dan nomor telepon belum dapat diubah.
    if (updatedProfile.email != _profile.email ||
        updatedProfile.phone != _profile.phone) {
      _error = const ApiException(
        message: 'Saat ini hanya nama yang dapat diperbarui.',
        type: ApiErrorType.validation,
      );

      _notify();

      return false;
    }

    // Menghindari request jika tidak ada perubahan.
    if (name == _profile.name) {
      _notify();
      return true;
    }

    _isSaving = true;
    _notify();

    try {
      final result = await _repository.updateProfile(name: name);

      if (!_sessionActive) return false;

      _validateIdentity(result);

      // Menggunakan data terbaru dari backend.
      _profile = _mapProfile(result);
      _hasLoaded = true;

      _notify();

      // Menyinkronkan identitas akun global.
      await _authProvider.refreshUser();

      return _sessionActive;
    } on ApiException catch (exception) {
      if (!_sessionActive) return false;

      _error = exception;

      return false;
    } catch (_) {
      if (!_sessionActive) return false;

      _error = const ApiException(
        message: 'Gagal memperbarui profil.',
        type: ApiErrorType.unknown,
      );

      return false;
    } finally {
      _isSaving = false;
      _notify();
    }
  }

  // Menghapus pesan error.
  void clearError() {
    if (_disposed || _error == null) return;

    _error = null;
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;

    _loadCancelToken?.cancel();
    _loadCancelToken = null;

    super.dispose();
  }
}
