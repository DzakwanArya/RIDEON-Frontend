import 'env_config.dart';

class ApiConfig {
  ApiConfig._();

  // Mengambil base URL berdasarkan environment
  static String get baseUrl => EnvConfig.apiBaseUrl;

  // Batas waktu komunikasi REST API
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);

  // Format komunikasi dengan backend
  static const Map<String, String> headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };
}
