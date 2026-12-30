import 'package:dio/dio.dart';

import 'api_exception.dart';
import 'api_response.dart';
import 'paginated_response.dart';
import 'pagination_meta.dart';

class ApiResponseParser {
  ApiResponseParser._();

  // Memvalidasi HTTP status dan envelope JSON
  static Map<String, dynamic> _readEnvelope(
    Response<dynamic> response,
  ) {
    final statusCode = response.statusCode;
    final body = response.data;

    if (statusCode == null) {
      throw ApiException.invalidResponse();
    }

    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException.fromResponse(
        statusCode: statusCode,
        body: body,
        retryAfter: response.headers.value(
          'retry-after',
        ),
      );
    }

    if (body is! Map<String, dynamic>) {
      throw ApiException.invalidResponse(
        statusCode: statusCode,
      );
    }

    final success = body['success'];
    final message = body['message'];

    if (success is! bool ||
        message is! String ||
        !body.containsKey('data')) {
      throw ApiException.invalidResponse(
        statusCode: statusCode,
      );
    }

    // Menolak response gagal dengan status HTTP sukses
    if (!success) {
      throw ApiException.invalidResponse(
        statusCode: statusCode,
      );
    }

    return body;
  }

  // Membaca response dengan data objek
  static ApiResponse<T> parseObject<T>(
    Response<dynamic> response, {
    required T Function(
      Map<String, dynamic> json,
    ) fromJson,
  }) {
    final body = _readEnvelope(response);
    final rawData = body['data'];

    if (rawData is! Map<String, dynamic>) {
      throw ApiException.invalidResponse(
        statusCode: response.statusCode,
      );
    }

    final data = _decode(
      () => fromJson(rawData),
      response.statusCode,
    );

    return ApiResponse<T>(
      success: true,
      message: body['message'] as String,
      data: data,
    );
  }

  // Membaca response berupa daftar objek
  static ApiResponse<List<T>> parseList<T>(
    Response<dynamic> response, {
    required T Function(
      Map<String, dynamic> json,
    ) fromJson,
  }) {
    final body = _readEnvelope(response);

    final data = _decodeList(
      body['data'],
      fromJson,
      response.statusCode,
    );

    return ApiResponse<List<T>>(
      success: true,
      message: body['message'] as String,
      data: data,
    );
  }

  // Membaca response dengan pagination
  static PaginatedResponse<T> parsePaginated<T>(
    Response<dynamic> response, {
    required T Function(
      Map<String, dynamic> json,
    ) fromJson,
  }) {
    final body = _readEnvelope(response);
    final rawMeta = body['meta'];

    if (rawMeta is! Map<String, dynamic>) {
      throw ApiException.invalidResponse(
        statusCode: response.statusCode,
      );
    }

    final data = _decodeList(
      body['data'],
      fromJson,
      response.statusCode,
    );

    final meta = _decode(
      () => PaginationMeta.fromJson(rawMeta),
      response.statusCode,
    );

    return PaginatedResponse<T>(
      success: true,
      message: body['message'] as String,
      data: data,
      meta: meta,
    );
  }

  // Membaca response logout dan delete
  static ApiResponse<void> parseEmpty(
    Response<dynamic> response,
  ) {
    final body = _readEnvelope(response);

    if (body['data'] != null) {
      throw ApiException.invalidResponse(
        statusCode: response.statusCode,
      );
    }

    return ApiResponse<void>(
      success: true,
      message: body['message'] as String,
    );
  }

  // Membaca envelope tanpa konversi model
  static ApiResponse<dynamic> parseRaw(
    Response<dynamic> response,
  ) {
    final body = _readEnvelope(response);

    return ApiResponse<dynamic>(
      success: true,
      message: body['message'] as String,
      data: body['data'],
    );
  }

  // Mengubah daftar JSON menjadi model
  static List<T> _decodeList<T>(
    dynamic rawData,
    T Function(
      Map<String, dynamic> json,
    ) fromJson,
    int? statusCode,
  ) {
    if (rawData is! List) {
      throw ApiException.invalidResponse(
        statusCode: statusCode,
      );
    }

    return _decode(
      () {
        final result = <T>[];

        for (final item in rawData) {
          if (item is! Map<String, dynamic>) {
            throw ApiException.invalidResponse(
              statusCode: statusCode,
            );
          }

          result.add(fromJson(item));
        }

        return List<T>.unmodifiable(result);
      },
      statusCode,
    );
  }

  // Menangani kesalahan konversi JSON
  static T _decode<T>(
    T Function() decoder,
    int? statusCode,
  ) {
    try {
      return decoder();
    } on FormatException {
      throw ApiException.invalidResponse(
        statusCode: statusCode,
      );
    } on TypeError {
      throw ApiException.invalidResponse(
        statusCode: statusCode,
      );
    } on ArgumentError {
      throw ApiException.invalidResponse(
        statusCode: statusCode,
      );
    }
  }
}
