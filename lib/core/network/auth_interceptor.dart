import 'package:dio/dio.dart';

import '../config/api_config.dart';
import '../constants/api_endpoints.dart';
import '../storage/secure_storage_service.dart';

typedef UnauthorizedHandler = Future<void> Function(String token);

/// Interceptor autentikasi REST API.
class AuthInterceptor extends Interceptor {
  final SecureStorageService _storageService;

  UnauthorizedHandler? onUnauthorized;

  AuthInterceptor(this._storageService);

  // Memastikan request menuju backend yang diizinkan.
  bool _isTrustedRequest(Uri requestUri) {
    final baseUri = Uri.parse(ApiConfig.baseUrl);

    return requestUri.scheme == baseUri.scheme &&
        requestUri.host == baseUri.host &&
        requestUri.port == baseUri.port &&
        requestUri.path.startsWith(baseUri.path) &&
        requestUri.userInfo.isEmpty;
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      // Menghapus header autentikasi sebelumnya.
      options.headers.removeWhere(
        (key, value) => key.toLowerCase() == 'authorization',
      );

      // Mencegah pengiriman token ke server lain.
      if (!_isTrustedRequest(options.uri)) {
        handler.reject(
          DioException(
            requestOptions: options,
            type: DioExceptionType.unknown,
            error: 'Tujuan request tidak diizinkan.',
          ),
        );

        return;
      }

      // Memeriksa kebutuhan autentikasi endpoint.
      final requiresAuth =
          ApiEndpoints.requiresAuth(options.path) &&
          options.extra['requiresAuth'] != false;

      if (!requiresAuth) {
        handler.next(options);

        return;
      }

      // Mengambil token environment aktif.
      final token = await _storageService.getToken();

      final isExpired = await _storageService.isTokenExpired();

      // Menolak protected request tanpa token.
      if (token == null || token.isEmpty || isExpired) {
        if (token != null && token.isNotEmpty) {
          await onUnauthorized?.call(token);
        }

        handler.reject(
          DioException(
            requestOptions: options,
            response: Response<dynamic>(
              requestOptions: options,
              statusCode: 401,
              data: {
                'success': false,
                'message': 'Sesi autentikasi tidak valid.',
                'data': null,
              },
            ),
            type: DioExceptionType.badResponse,
          ),
        );

        return;
      }

      // Menambahkan Bearer Token.
      options.headers['Authorization'] = 'Bearer $token';

      handler.next(options);
    } catch (_) {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.unknown,
          error: 'Gagal menyiapkan autentikasi.',
        ),
      );
    }
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    try {
      final options = err.requestOptions;

      final requiresAuth =
          ApiEndpoints.requiresAuth(options.path) &&
          options.extra['requiresAuth'] != false;

      // Menangani HTTP 401 pada protected endpoint.
      if (err.response?.statusCode == 401 &&
          requiresAuth &&
          _isTrustedRequest(options.uri)) {
        String? authorization;

        for (final entry in options.headers.entries) {
          if (entry.key.toLowerCase() == 'authorization') {
            authorization = entry.value.toString();

            break;
          }
        }

        // Mengambil token dari request yang gagal.
        if (authorization != null && authorization.startsWith('Bearer ')) {
          final requestToken = authorization.substring(7);

          final callback = onUnauthorized;

          if (requestToken.isNotEmpty && callback != null) {
            await callback(requestToken);
          }
        }
      }
    } catch (_) {
      // Mempertahankan error asli dari backend.
    }

    handler.next(err);
  }
}
