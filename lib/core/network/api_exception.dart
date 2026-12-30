import 'package:dio/dio.dart';

enum ApiErrorType {
  network,
  timeout,
  unauthorized,
  forbidden,
  notFound,
  validation,
  rateLimit,
  server,
  invalidResponse,
  cancelled,
  security,
  unknown,
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, dynamic>? errors;
  final ApiErrorType type;
  final int? retryAfterSeconds;

  static const int defaultRetryAfterSeconds = 60;

  const ApiException({
    required this.message,
    this.statusCode,
    this.errors,
    this.type = ApiErrorType.unknown,
    this.retryAfterSeconds,
  });

  // Memeriksa jenis kesalahan.
  bool get isUnauthorized =>
      statusCode == 401 || type == ApiErrorType.unauthorized;

  bool get isForbidden => statusCode == 403 || type == ApiErrorType.forbidden;

  bool get isNotFound => statusCode == 404 || type == ApiErrorType.notFound;

  bool get isValidationError =>
      statusCode == 422 || type == ApiErrorType.validation;

  bool get isRateLimited => statusCode == 429 || type == ApiErrorType.rateLimit;

  bool get isServerError =>
      type == ApiErrorType.server ||
      (statusCode != null && statusCode! >= 500 && statusCode! < 600);

  bool get isNetworkError => type == ApiErrorType.network;

  bool get isTimeout => type == ApiErrorType.timeout;

  bool get isCancelled => type == ApiErrorType.cancelled;

  // Mengambil pesan validasi berdasarkan field.
  List<String> fieldErrors(String field) {
    final value = errors?[field];

    if (value is List) {
      return value
          .whereType<String>()
          .where((item) => item.trim().isNotEmpty)
          .toList(growable: false);
    }

    if (value is String && value.trim().isNotEmpty) {
      return [value];
    }

    return const [];
  }

  // Mengambil pesan validasi pertama.
  String? firstFieldError(String field) {
    final messages = fieldErrors(field);

    return messages.isEmpty ? null : messages.first;
  }

  // Mengumpulkan seluruh pesan validasi.
  List<String> get allValidationErrors {
    final fields = errors;

    if (fields == null) {
      return const [];
    }

    return fields.keys.expand(fieldErrors).toList(growable: false);
  }

  // Menangani format response yang tidak sesuai.
  factory ApiException.invalidResponse({int? statusCode}) {
    return ApiException(
      message: 'Format response server tidak valid.',
      statusCode: statusCode,
      type: ApiErrorType.invalidResponse,
    );
  }

  // Membuat exception rate limit.
  factory ApiException.rateLimited(int seconds) {
    final waitSeconds = seconds < 0 ? 0 : seconds;

    return ApiException(
      message: waitSeconds > 0
          ? 'Terlalu banyak permintaan. '
                'Silakan tunggu $waitSeconds detik.'
          : 'Terlalu banyak permintaan. Silakan coba kembali.',
      statusCode: 429,
      type: ApiErrorType.rateLimit,
      retryAfterSeconds: waitSeconds,
    );
  }

  // Membaca header Retry-After secara aman.
  static String? readRetryAfter(Headers? headers) {
    final values = headers?['retry-after'];

    if (values == null || values.isEmpty) {
      return null;
    }

    return values.first;
  }

  // Memeriksa apakah request hanya membaca data.
  static bool _isReadOnlyRequest(String method) {
    final normalized = method.toUpperCase();

    return normalized == 'GET' ||
        normalized == 'HEAD' ||
        normalized == 'OPTIONS';
  }

  // Mengubah DioException menjadi ApiException.
  factory ApiException.fromDioException(DioException error) {
    final originalError = error.error;

    // Mempertahankan exception dari interceptor.
    if (originalError is ApiException) {
      return originalError;
    }

    final response = error.response;

    // Menangani HTTP 429 secara terpusat.
    if (response?.statusCode == 429) {
      return ApiException.fromResponse(
        statusCode: 429,
        body: response?.data,
        retryAfter: readRetryAfter(response?.headers),
      );
    }

    final isReadOnly = _isReadOnlyRequest(error.requestOptions.method);

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return ApiException(
          message: isReadOnly
              ? 'Waktu koneksi habis. Silakan coba lagi.'
              : 'Waktu permintaan habis dan hasil belum dapat '
                    'dipastikan. Periksa kondisi data sebelum '
                    'mengirim ulang.',
          type: ApiErrorType.timeout,
        );

      case DioExceptionType.connectionError:
        return ApiException(
          message: isReadOnly
              ? 'Tidak dapat terhubung ke server. '
                    'Periksa koneksi internet.'
              : 'Koneksi terputus dan hasil permintaan belum '
                    'dapat dipastikan. Periksa data sebelum '
                    'mengirim ulang.',
          type: ApiErrorType.network,
        );

      case DioExceptionType.badCertificate:
        return const ApiException(
          message: 'Sertifikat keamanan server tidak valid.',
          type: ApiErrorType.security,
        );

      case DioExceptionType.cancel:
        return const ApiException(
          message: 'Permintaan dibatalkan.',
          type: ApiErrorType.cancelled,
        );

      case DioExceptionType.badResponse:
        return ApiException.fromResponse(
          statusCode: response?.statusCode,
          body: response?.data,
          retryAfter: readRetryAfter(response?.headers),
        );

      case DioExceptionType.unknown:
        if (originalError is FormatException) {
          return ApiException.invalidResponse(statusCode: response?.statusCode);
        }

        return ApiException(
          message: isReadOnly
              ? 'Terjadi kesalahan. Silakan coba lagi.'
              : 'Hasil permintaan belum dapat dipastikan. '
                    'Periksa kondisi data sebelum mengirim ulang.',
          type: ApiErrorType.unknown,
        );
    }
  }

  // Membaca error response backend.
  factory ApiException.fromResponse({
    required int? statusCode,
    dynamic body,
    String? retryAfter,
  }) {
    // Menggunakan waktu tunggu dari server jika tersedia.
    if (statusCode == 429) {
      final seconds =
          parseRetryAfterSeconds(retryAfter) ?? defaultRetryAfterSeconds;

      return ApiException.rateLimited(seconds);
    }

    String? serverMessage;
    Map<String, dynamic>? validationErrors;

    if (body is Map<String, dynamic>) {
      final rawMessage = body['message'];
      final rawErrors = body['errors'];

      if (rawMessage is String && rawMessage.trim().isNotEmpty) {
        serverMessage = rawMessage.trim();
      }

      if (rawErrors is Map<String, dynamic>) {
        validationErrors = rawErrors;
      }
    }

    final String message;
    final ApiErrorType type;

    switch (statusCode) {
      case 400:
        message = serverMessage ?? 'Permintaan tidak valid.';
        type = ApiErrorType.unknown;
        break;

      case 401:
        message = 'Autentikasi diperlukan atau sesi telah berakhir.';
        type = ApiErrorType.unauthorized;
        break;

      case 403:
        message = 'Kamu tidak memiliki akses.';
        type = ApiErrorType.forbidden;
        break;

      case 404:
        message = 'Data tidak ditemukan.';
        type = ApiErrorType.notFound;
        break;

      case 405:
        message = 'Metode permintaan tidak diizinkan.';
        type = ApiErrorType.unknown;
        break;

      case 408:
        message =
            'Waktu permintaan habis. Periksa kondisi data '
            'sebelum mencoba kembali.';
        type = ApiErrorType.timeout;
        break;

      case 419:
        message = 'Sesi permintaan tidak valid.';
        type = ApiErrorType.unknown;
        break;

      case 422:
        message = serverMessage ?? 'Data yang dimasukkan tidak valid.';
        type = ApiErrorType.validation;
        break;

      case 503:
        message = 'Layanan server sedang tidak tersedia.';
        type = ApiErrorType.server;
        break;

      case 504:
        message =
            'Waktu respons server habis. '
            'Hasil permintaan mungkin belum pasti.';
        type = ApiErrorType.timeout;
        break;

      default:
        if (statusCode != null && statusCode >= 500 && statusCode < 600) {
          message = 'Server sedang mengalami gangguan.';
          type = ApiErrorType.server;
        } else {
          message = 'Terjadi kesalahan pada server.';
          type = ApiErrorType.unknown;
        }
    }

    return ApiException(
      message: message,
      statusCode: statusCode,
      errors: statusCode == 422 ? validationErrors : null,
      type: type,
    );
  }

  // Membaca Retry-After dalam format detik atau HTTP-date.
  static int? parseRetryAfterSeconds(String? value, {DateTime? now}) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final normalized = value.trim();

    // Membaca format durasi dalam detik.
    if (RegExp(r'^\d+$').hasMatch(normalized)) {
      final seconds = int.tryParse(normalized);

      if (seconds == null || seconds > 2147483647) {
        return null;
      }

      return seconds;
    }

    // Membaca format tanggal standar HTTP.
    final match = RegExp(
      r'^[A-Za-z]{3}, (\d{2}) ([A-Za-z]{3}) '
      r'(\d{4}) (\d{2}):(\d{2}):(\d{2}) GMT$',
    ).firstMatch(normalized);

    if (match == null) {
      return null;
    }

    const months = [
      'jan',
      'feb',
      'mar',
      'apr',
      'may',
      'jun',
      'jul',
      'aug',
      'sep',
      'oct',
      'nov',
      'dec',
    ];

    final month = months.indexOf(match.group(2)!.toLowerCase()) + 1;

    if (month == 0) {
      return null;
    }

    final day = int.parse(match.group(1)!);
    final year = int.parse(match.group(3)!);
    final hour = int.parse(match.group(4)!);
    final minute = int.parse(match.group(5)!);
    final second = int.parse(match.group(6)!);

    final retryDate = DateTime.utc(year, month, day, hour, minute, second);

    // Menolak tanggal yang tidak valid.
    if (retryDate.year != year ||
        retryDate.month != month ||
        retryDate.day != day ||
        retryDate.hour != hour ||
        retryDate.minute != minute ||
        retryDate.second != second) {
      return null;
    }

    final currentTime = (now ?? DateTime.now()).toUtc();

    final difference = retryDate.difference(currentTime).inMilliseconds;

    if (difference <= 0) {
      return 0;
    }

    // Membulatkan waktu tunggu ke atas.
    final seconds = (difference + 999) ~/ 1000;

    return seconds > 2147483647 ? 2147483647 : seconds;
  }

  @override
  String toString() => message;
}
