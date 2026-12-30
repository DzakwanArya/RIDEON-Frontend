import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/api_config.dart';
import '../config/env_config.dart';

/// Penyimpanan sesi autentikasi RIDEON.
class SecureStorageService {
  final FlutterSecureStorage _storage;

  SecureStorageService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  // Memisahkan token berdasarkan environment dan backend.
  late final String _namespace =
      'rideon_session_v2_'
      '${EnvConfig.environment.name}_'
      '${Uri.encodeComponent(ApiConfig.baseUrl)}';

  String get _tokenKey => '${_namespace}_access_token';

  String get _expiresAtKey => '${_namespace}_access_token_expires_at';

  Future<void>? _legacyCleanup;

  // Menghapus token lama yang belum memiliki namespace.
  Future<void> _removeLegacySession() {
    return _legacyCleanup ??= _deleteLegacyKeys();
  }

  Future<void> _deleteLegacyKeys() async {
    await _storage.delete(key: 'access_token');

    await _storage.delete(key: 'access_token_expires_at');
  }

  // Menyimpan access token Laravel Sanctum.
  Future<void> saveToken(String token) async {
    final normalizedToken = token.trim();

    if (normalizedToken.isEmpty) {
      throw ArgumentError('Access token tidak boleh kosong.');
    }

    await _removeLegacySession();

    // Menghapus metadata sesi sebelumnya.
    await _storage.delete(key: _expiresAtKey);

    await _storage.write(key: _tokenKey, value: normalizedToken);
  }

  // Mengambil token dari environment aktif.
  Future<String?> getToken() async {
    await _removeLegacySession();

    final token = await _storage.read(key: _tokenKey);

    if (token == null || token.trim().isEmpty) {
      return null;
    }

    return token.trim();
  }

  // Memeriksa ketersediaan access token.
  Future<bool> hasToken() async {
    final token = await getToken();

    return token != null && token.isNotEmpty;
  }

  // Menyimpan waktu kedaluwarsa token.
  Future<void> saveTokenExpiration(DateTime? expiresAt) async {
    if (expiresAt == null) {
      await _storage.delete(key: _expiresAtKey);

      return;
    }

    await _storage.write(
      key: _expiresAtKey,
      value: expiresAt.toUtc().toIso8601String(),
    );
  }

  // Mengambil waktu kedaluwarsa token.
  Future<DateTime?> getTokenExpiration() async {
    final value = await _storage.read(key: _expiresAtKey);

    if (value == null) {
      return null;
    }

    return DateTime.tryParse(value);
  }

  // Memeriksa masa berlaku token.
  Future<bool> isTokenExpired() async {
    final value = await _storage.read(key: _expiresAtKey);

    if (value == null) {
      return false;
    }

    final expiresAt = DateTime.tryParse(value);

    // Menolak metadata kedaluwarsa yang tidak valid.
    if (expiresAt == null) {
      return true;
    }

    return !expiresAt.isAfter(DateTime.now().toUtc());
  }

  // Memeriksa validitas sesi lokal.
  Future<bool> hasValidToken() async {
    if (!await hasToken()) {
      return false;
    }

    return !await isTokenExpired();
  }

  // Menghapus sesi dari environment aktif.
  Future<void> deleteToken() async {
    await _removeLegacySession();

    await _storage.delete(key: _tokenKey);

    await _storage.delete(key: _expiresAtKey);
  }
}
