import 'package:flutter/material.dart';

import '../models/profile_model.dart';
import '../repositories/profile_repository.dart';

class ProfileProvider extends ChangeNotifier {
  final ProfileRepository _repository;

  ProfileProvider({
    ProfileRepository? repository,
  }) : _repository = repository ?? ProfileRepository();

  ProfileModel _profile = ProfileModel.empty;

  bool _isLoading = false;
  bool _isSaving = false;
  bool _hasLoaded = false;
  bool _disposed = false;

  String? _error;

  ProfileModel get profile => _profile;

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get hasLoaded => _hasLoaded;

  String? get error => _error;

  bool get canEdit =>
      _hasLoaded && !_isLoading && !_isSaving && !_disposed;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  // Memuat profil pengguna.
  Future<void> loadProfile() async {
    if (_isLoading || _isSaving || _disposed) return;

    _isLoading = true;
    _error = null;
    _notify();

    try {
      _profile = await _repository.getProfile();
      _hasLoaded = true;
    } catch (_) {
      _error = 'Gagal memuat profil.';
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  // Memvalidasi informasi profil.
  bool _isValid(ProfileModel profile) {
    final emailPattern = RegExp(
      r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
    );

    final phonePattern = RegExp(
      r'^\+?[0-9]{8,15}$',
    );

    return profile.name.trim().length >= 3 &&
        profile.name.trim().length <= 100 &&
        emailPattern.hasMatch(profile.email.trim()) &&
        (profile.phone.isEmpty ||
            phonePattern.hasMatch(profile.phone));
  }

  // Memperbarui profil pengguna.
  Future<bool> updateProfile(
    ProfileModel profile,
  ) async {
    if (!canEdit) return false;

    if (!_isValid(profile)) {
      _error = 'Informasi profil tidak valid.';
      _notify();

      return false;
    }

    _isSaving = true;
    _error = null;
    _notify();

    try {
      await _repository.saveProfile(profile);

      _profile = profile;

      return true;
    } catch (_) {
      _error = 'Gagal menyimpan perubahan profil.';

      return false;
    } finally {
      _isSaving = false;
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}