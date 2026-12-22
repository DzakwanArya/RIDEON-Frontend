import 'package:dio/dio.dart';

import '../storage/secure_storage_service.dart';

class AuthInterceptor extends Interceptor {
  final SecureStorageService _storageService;

  AuthInterceptor(this._storageService);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      // Melewati token untuk endpoint publik
      if (options.extra['requiresAuth'] == false) {
        handler.next(options);
        return;
      }

      // Mengambil token dari secure storage
      final token = await _storageService.getToken();

      // Menambahkan Bearer Token pada request
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }

      handler.next(options);
    } catch (error) {
      // Menangani kegagalan pembacaan token
      handler.reject(
        DioException(
          requestOptions: options,
          error: error,
          type: DioExceptionType.unknown,
        ),
      );
    }
  }
}
