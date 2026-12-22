import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rideon/core/network/api_exception.dart';

void main() {
  group('ApiException', () {
    // Menguji timeout saat pemrosesan data
    test('Handles transform timeout', () {
      final error = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.transformTimeout,
      );

      final exception = ApiException.fromDioException(error);

      expect(
        exception.message,
        'Waktu pemrosesan data habis. Silakan coba lagi.',
      );
    });

    // Menguji koneksi timeout
    test('Handles connection timeout', () {
      final error = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionTimeout,
      );

      final exception = ApiException.fromDioException(error);

      expect(exception.message, 'Waktu koneksi habis. Silakan coba lagi.');
    });

    // Menguji kegagalan koneksi
    test('Handles connection error', () {
      final error = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionError,
      );

      final exception = ApiException.fromDioException(error);

      expect(exception.message, 'Tidak dapat terhubung ke server.');
    });

    // Menguji response unauthorized
    test('Handles unauthorized response', () {
      final request = RequestOptions(path: '/test');

      final error = DioException(
        requestOptions: request,
        type: DioExceptionType.badResponse,
        response: Response(requestOptions: request, statusCode: 401),
      );

      final exception = ApiException.fromDioException(error);

      expect(exception.statusCode, 401);
      expect(
        exception.message,
        'Autentikasi diperlukan atau sesi telah berakhir.',
      );
    });

    // Menguji validasi data Laravel
    test('Handles validation errors', () {
      final request = RequestOptions(path: '/test');

      final error = DioException(
        requestOptions: request,
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: request,
          statusCode: 422,
          data: {
            'message': 'Validation failed',
            'errors': {
              'email': ['Email tidak valid'],
            },
          },
        ),
      );

      final exception = ApiException.fromDioException(error);

      expect(exception.statusCode, 422);
      expect(exception.message, 'Validation failed');
      expect(exception.errors?['email'], ['Email tidak valid']);
    });

    // Menguji gangguan server
    test('Handles internal server error', () {
      final request = RequestOptions(path: '/test');

      final error = DioException(
        requestOptions: request,
        type: DioExceptionType.badResponse,
        response: Response(requestOptions: request, statusCode: 500),
      );

      final exception = ApiException.fromDioException(error);

      expect(exception.statusCode, 500);
      expect(exception.message, 'Server sedang mengalami gangguan.');
    });
  });
}
