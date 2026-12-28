import 'app_environment.dart';

class EnvConfig {
  EnvConfig._();

  // Membaca konfigurasi dari dart-define
  static const String _environment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  static const String _apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static const String appName = 'RIDEON';
  static const String appVersion = '1.0.0';

  // Mengambil environment aktif
  static AppEnvironment get environment {
    return parseEnvironment(_environment);
  }

  static bool get isDevelopment => environment == AppEnvironment.development;

  static bool get isStaging => environment == AppEnvironment.staging;

  static bool get isProduction => environment == AppEnvironment.production;

  // Mengaktifkan logging hanya pada development
  static bool get enableLogging => isDevelopment;

  // Mengambil alamat backend aktif
  static String get apiBaseUrl {
    return resolveBaseUrl(environment: environment, configuredUrl: _apiBaseUrl);
  }

  // Mengubah string menjadi enum environment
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

  // Memvalidasi dan merapikan alamat backend
  static String resolveBaseUrl({
    required AppEnvironment environment,
    required String configuredUrl,
  }) {
    var url = configuredUrl.trim();

    if (url.isEmpty) {
      if (environment == AppEnvironment.development) {
        url = 'http://10.0.2.2:8000/api/v1/';
      } else {
        throw StateError('API_BASE_URL wajib diisi untuk ${environment.name}.');
      }
    }

    final uri = Uri.tryParse(url);

    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        !['http', 'https'].contains(uri.scheme) ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw ArgumentError('API_BASE_URL tidak valid.');
    }

    // Staging dan production wajib menggunakan HTTPS
    if (environment != AppEnvironment.development && uri.scheme != 'https') {
      throw ArgumentError(
        'Environment ${environment.name} wajib menggunakan HTTPS.',
      );
    }

    return url.endsWith('/') ? url : '$url/';
  }

  // Memastikan konfigurasi valid saat aplikasi dimulai
  static void validate() {
    resolveBaseUrl(environment: environment, configuredUrl: _apiBaseUrl);
  }
}
