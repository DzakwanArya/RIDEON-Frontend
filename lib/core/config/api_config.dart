
import 'env_config.dart';

class ApiConfig {
  ApiConfig._();

  // Konfigurasi alamat REST API
  static String get baseUrl => EnvConfig.apiBaseUrl;

  static const String version = EnvConfig.apiVersion;

  // Batas waktu komunikasi server
  static const Duration connectTimeout = Duration(seconds: 30);

  static const Duration receiveTimeout = Duration(seconds: 30);

  static const Duration sendTimeout = Duration(seconds: 30);

  // Konfigurasi pagination backend
  static const int defaultPage = 1;

  static const int defaultPerPage = 20;

  static const int maxPerPage = 100;

  // Konfigurasi data bisnis
  static const String businessTimezone = 'Asia/Jakarta';

  static const String dateFormat = 'yyyy-MM-dd';

  static const int monetaryDecimalPlaces = 2;

  // Header standar REST API
  static const Map<String, String> headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  // Mencegah pengalihan request autentikasi
  static const bool followRedirects = false;

  // Menyesuaikan jumlah data per halaman
  static int normalizePerPage(int perPage) {
    return perPage.clamp(1, maxPerPage).toInt();
  }
}
