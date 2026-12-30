import 'package:flutter/foundation.dart';

import 'app_environment.dart';

/// Konfigurasi environment aplikasi RIDEON.
class EnvConfig {
  EnvConfig._();

  // Membaca environment berdasarkan build mode.
  static const String _environment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: kReleaseMode ? 'production' : 'development',
  );

  // Membaca base URL dari konfigurasi build.
  static const String _apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  // Identitas aplikasi.
  static const String appName = 'RIDEON';
  static const String appVersion = '1.0.0';
  static const String apiVersion = 'v1';

  // API production Railway.
  static const String productionBaseUrl =
      'https://rideon-backend-production.up.railway.app/api/v1/';

  // API pengembangan lokal.
  static const String localBaseUrl = 'http://127.0.0.1:8000/api/v1/';

  // API backend lokal untuk Android Emulator.
  static const String emulatorBaseUrl = 'http://10.0.2.2:8000/api/v1/';

  // Mengambil environment aktif.
  static AppEnvironment get environment {
    return parseEnvironment(_environment);
  }

  static bool get isRelease => kReleaseMode;

  static bool get isDevelopment => environment == AppEnvironment.development;

  static bool get isStaging => environment == AppEnvironment.staging;

  static bool get isProduction => environment == AppEnvironment.production;

  // Logging hanya diizinkan pada debug development.
  static bool get enableLogging => kDebugMode && isDevelopment;

  // Mengambil base URL API aktif.
  static String get apiBaseUrl {
    return resolveBaseUrl(environment: environment, configuredUrl: _apiBaseUrl);
  }

  // Mengubah konfigurasi menjadi enum environment.
  static AppEnvironment parseEnvironment(String value) {
    switch (value.toLowerCase().trim()) {
      case 'development':
        return AppEnvironment.development;

      case 'staging':
        return AppEnvironment.staging;

      case 'production':
        return AppEnvironment.production;

      default:
        throw ArgumentError('Environment tidak valid: $value');
    }
  }

  // Menentukan base URL berdasarkan environment.
  static String resolveBaseUrl({
    required AppEnvironment environment,
    required String configuredUrl,
  }) {
    var url = configuredUrl.trim();

    // Menggunakan production API jika tidak ada override.
    if (url.isEmpty) {
      if (environment == AppEnvironment.staging) {
        throw StateError('API_BASE_URL staging belum tersedia.');
      }

      url = productionBaseUrl;
    }

    final uri = Uri.tryParse(url);

    // Memvalidasi struktur URL backend.
    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        !['http', 'https'].contains(uri.scheme) ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw ArgumentError('API_BASE_URL tidak valid.');
    }

    // Release, staging, dan production wajib HTTPS.
    final requiresHttps =
        kReleaseMode || environment != AppEnvironment.development;

    if (requiresHttps && uri.scheme != 'https') {
      throw ArgumentError('Konfigurasi API ini wajib menggunakan HTTPS.');
    }

    // Memastikan prefix API sesuai kontrak.
    final normalizedPath = uri.path.replaceFirst(RegExp(r'/+$'), '');

    if (normalizedPath != '/api/$apiVersion') {
      throw ArgumentError(
        'API_BASE_URL wajib menggunakan '
        'prefix /api/$apiVersion.',
      );
    }

    // Memastikan base URL diakhiri garis miring.
    return uri.replace(path: '$normalizedPath/').toString();
  }

  // Memvalidasi konfigurasi saat aplikasi dimulai.
  static void validate() {
    resolveBaseUrl(environment: environment, configuredUrl: _apiBaseUrl);
  }
}
