import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config/api_config.dart';
import '../config/env_config.dart';
import '../constants/api_endpoints.dart';
import '../storage/secure_storage_service.dart';

import 'api_exception.dart';
import 'auth_interceptor.dart';
import 'rate_limit_interceptor.dart';

class ApiClient {
  late final Dio _dio;
  late final AuthInterceptor _authInterceptor;

  ApiClient(SecureStorageService storageService) {
    // Konfigurasi HTTP client.
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        sendTimeout: ApiConfig.sendTimeout,
        headers: ApiConfig.headers,
        responseType: ResponseType.json,
        followRedirects: ApiConfig.followRedirects,
        receiveDataWhenStatusError: true,
        validateStatus: (status) {
          return status != null && status >= 200 && status < 300;
        },
      ),
    );

    // Mendaftarkan auth interceptor.
    _authInterceptor = AuthInterceptor(storageService);

    _dio.interceptors.add(RateLimitInterceptor());
    _dio.interceptors.add(_authInterceptor);

    // Logging tanpa token dan data sensitif.
    if (kDebugMode && EnvConfig.enableLogging) {
      _dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            debugPrint('[RIDEON API] ${options.method} request');

            handler.next(options);
          },
          onResponse: (response, handler) {
            debugPrint('[RIDEON API] HTTP ${response.statusCode}');

            handler.next(response);
          },
          onError: (error, handler) {
            debugPrint('[RIDEON API] Error: ${error.type.name}');

            handler.next(error);
          },
        ),
      );
    }
  }

  // Menghubungkan interceptor dengan session manager.
  void setUnauthorizedHandler(UnauthorizedHandler? handler) {
    _authInterceptor.onUnauthorized = handler;
  }

  // Memvalidasi endpoint relatif.
  String _normalizePath(String path) {
    final normalized = path.trim();
    final uri = Uri.tryParse(normalized);

    if (uri == null ||
        normalized.isEmpty ||
        normalized.startsWith('/') ||
        normalized.contains('\\') ||
        uri.hasScheme ||
        uri.hasAuthority ||
        uri.hasFragment ||
        uri.hasQuery ||
        uri.pathSegments.any((segment) => segment == '..' || segment == '.')) {
      throw ArgumentError('Endpoint API tidak valid.');
    }

    return normalized;
  }

  // Menentukan kebutuhan autentikasi request.
  Options _prepareOptions(String path, Options? options) {
    final requestOptions = options ?? Options();

    final extra = <String, dynamic>{...?requestOptions.extra};

    extra['requiresAuth'] =
        ApiEndpoints.requiresAuth(path) && extra['requiresAuth'] != false;

    return requestOptions.copyWith(extra: extra, followRedirects: false);
  }

  // Mengubah DioException menjadi ApiException.
  Future<Response<T>> _execute<T>(
    Future<Response<T>> Function() request,
  ) async {
    try {
      return await request();
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  // GET: mengambil data.
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    final endpoint = _normalizePath(path);

    return _execute(
      () => _dio.get<T>(
        endpoint,
        queryParameters: queryParameters,
        options: _prepareOptions(endpoint, options),
        cancelToken: cancelToken,
      ),
    );
  }

  // POST: menambahkan data.
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Options? options,
    CancelToken? cancelToken,
  }) {
    final endpoint = _normalizePath(path);

    return _execute(
      () => _dio.post<T>(
        endpoint,
        data: data,
        options: _prepareOptions(endpoint, options),
        cancelToken: cancelToken,
      ),
    );
  }

  // PUT: memperbarui seluruh data.
  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Options? options,
    CancelToken? cancelToken,
  }) {
    final endpoint = _normalizePath(path);

    return _execute(
      () => _dio.put<T>(
        endpoint,
        data: data,
        options: _prepareOptions(endpoint, options),
        cancelToken: cancelToken,
      ),
    );
  }

  // PATCH: memperbarui sebagian data.
  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Options? options,
    CancelToken? cancelToken,
  }) {
    final endpoint = _normalizePath(path);

    return _execute(
      () => _dio.patch<T>(
        endpoint,
        data: data,
        options: _prepareOptions(endpoint, options),
        cancelToken: cancelToken,
      ),
    );
  }

  // DELETE: menghapus data.
  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Options? options,
    CancelToken? cancelToken,
  }) {
    final endpoint = _normalizePath(path);

    return _execute(
      () => _dio.delete<T>(
        endpoint,
        data: data,
        options: _prepareOptions(endpoint, options),
        cancelToken: cancelToken,
      ),
    );
  }

  // Mengakses endpoint test.
  Future<Response<Map<String, dynamic>>> testConnection() {
    return get<Map<String, dynamic>>(ApiEndpoints.test);
  }

  // Mengakses endpoint health check.
  Future<Response<Map<String, dynamic>>> healthCheck() {
    return get<Map<String, dynamic>>(ApiEndpoints.health);
  }

  // Menutup koneksi HTTP.
  void dispose() {
    _authInterceptor.onUnauthorized = null;
    _dio.close(force: true);
  }
}
