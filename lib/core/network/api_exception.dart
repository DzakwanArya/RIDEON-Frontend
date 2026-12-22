import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, dynamic>? errors;

  const ApiException({required this.message, this.statusCode, this.errors});

  // Mengubah DioException menjadi pesan aplikasi
  factory ApiException.fromDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(
          message: 'Waktu koneksi habis. Silakan coba lagi.',
        );

      // Menangani timeout saat pemrosesan data
      case DioExceptionType.transformTimeout:
        return const ApiException(
          message: 'Waktu pemrosesan data habis. Silakan coba lagi.',
        );

      case DioExceptionType.connectionError:
        return const ApiException(message: 'Tidak dapat terhubung ke server.');

      case DioExceptionType.badCertificate:
        return const ApiException(
          message: 'Sertifikat keamanan server tidak valid.',
        );

      case DioExceptionType.cancel:
        return const ApiException(message: 'Permintaan dibatalkan.');

      case DioExceptionType.badResponse:
        return _handleResponse(error);

      case DioExceptionType.unknown:
        return const ApiException(
          message: 'Terjadi kesalahan. Silakan coba lagi.',
        );
    }
  }

  // Menangani HTTP status code dari backend
  static ApiException _handleResponse(DioException error) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;

    String? serverMessage;
    Map<String, dynamic>? validationErrors;

    // Mengambil pesan dan validasi dari response Laravel
    if (data is Map<String, dynamic>) {
      if (data['message'] is String) {
        serverMessage = data['message'] as String;
      }

      if (data['errors'] is Map<String, dynamic>) {
        validationErrors = data['errors'] as Map<String, dynamic>;
      }
    }

    final String message;

    switch (statusCode) {
      case 400:
        message = serverMessage ?? 'Permintaan tidak valid.';
        break;

      case 401:
        message = 'Autentikasi diperlukan atau sesi telah berakhir.';
        break;

      case 403:
        message = 'Kamu tidak memiliki akses.';
        break;

      case 404:
        message = 'Data tidak ditemukan.';
        break;

      case 422:
        message = serverMessage ?? 'Data yang dimasukkan tidak valid.';
        break;

      case 429:
        message = 'Terlalu banyak permintaan. Coba lagi nanti.';
        break;

      case 500:
      case 502:
      case 503:
      case 504:
        message = 'Server sedang mengalami gangguan.';
        break;

      default:
        message = 'Terjadi kesalahan pada server.';
    }

    return ApiException(
      message: message,
      statusCode: statusCode,
      errors: validationErrors,
    );
  }

  // Mengembalikan pesan exception
  @override
  String toString() => message;
}
