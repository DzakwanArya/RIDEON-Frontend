import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config/api_config.dart';
import '../config/env_config.dart';
import '../storage/secure_storage_service.dart';
import 'api_exception.dart';
import 'auth_interceptor.dart';

class ApiClient {
  late final Dio _dio;

  ApiClient(SecureStorageService storageService) {
    // Konfigurasi utama Dio
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        sendTimeout: ApiConfig.sendTimeout,
        headers: ApiConfig.headers,
      ),
    );

    // Menambahkan interceptor autentikasi
    _dio.interceptors.add(AuthInterceptor(storageService));

    // Logging hanya aktif pada debug development
    if (kDebugMode && EnvConfig.enableLogging) {
      _dio.interceptors.add(
        LogInterceptor(
          request: false,
          requestUrl: false,
          requestHeader: false,
          requestBody: false,
          responseUrl: false,
          responseHeader: false,
          responseBody: false,
          error: false,
          logPrint: (object) => debugPrint(object.toString()),
        ),
      );
    }
  }

  // Menjalankan request dan menangani error
  Future<Response<T>> _execute<T>(
    Future<Response<T>> Function() request,
  ) async {
    try {
      return await request();
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    }
  }

  // Mengambil data
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _execute(
      () =>
          _dio.get<T>(path, queryParameters: queryParameters, options: options),
    );
  }

  // Menambahkan data
  Future<Response<T>> post<T>(String path, {dynamic data, Options? options}) {
    return _execute(() => _dio.post<T>(path, data: data, options: options));
  }

  // Memperbarui seluruh data
  Future<Response<T>> put<T>(String path, {dynamic data, Options? options}) {
    return _execute(() => _dio.put<T>(path, data: data, options: options));
  }

  // Memperbarui sebagian data
  Future<Response<T>> patch<T>(String path, {dynamic data, Options? options}) {
    return _execute(() => _dio.patch<T>(path, data: data, options: options));
  }

  // Menghapus data
  Future<Response<T>> delete<T>(String path, {dynamic data, Options? options}) {
    return _execute(() => _dio.delete<T>(path, data: data, options: options));
  }

  // Menutup koneksi HTTP
  void dispose() {
    _dio.close(force: true);
  }
}
