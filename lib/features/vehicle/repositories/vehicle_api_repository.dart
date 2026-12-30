import 'package:dio/dio.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/api_response_parser.dart';
import '../../../core/network/paginated_response.dart';

import '../dto/vehicle_dto.dart';

/// Repository kendaraan yang terhubung dengan REST API.
class VehicleApiRepository {
  final ApiClient apiClient;

  const VehicleApiRepository({
    required this.apiClient,
  });

  // Mengambil satu halaman daftar kendaraan.
  Future<PaginatedResponse<VehicleDto>> getPage({
    int page = 1,
    int perPage = 20,
    CancelToken? cancelToken,
  }) async {
    if (page < 1) {
      throw ArgumentError.value(page, 'page');
    }

    if (perPage < 1 || perPage > 100) {
      throw ArgumentError.value(perPage, 'perPage');
    }

    final response = await apiClient.get<dynamic>(
      ApiEndpoints.vehicles,
      queryParameters: {
        'page': page,
        'per_page': perPage,
      },
      cancelToken: cancelToken,
    );

    return ApiResponseParser.parsePaginated<VehicleDto>(
      response,
      fromJson: VehicleDto.fromJson,
    );
  }

  // Mengambil seluruh kendaraan melalui pagination.
  Future<List<VehicleDto>> getAll({
    CancelToken? cancelToken,
  }) async {
    final vehicles = <int, VehicleDto>{};

    var page = 1;

    while (true) {
      final result = await getPage(
        page: page,
        perPage: 100,
        cancelToken: cancelToken,
      );

      if (result.meta.currentPage != page) {
        throw ApiException.invalidResponse();
      }

      for (final vehicle in result.data) {
        vehicles[vehicle.id] = vehicle;
      }

      if (!result.meta.hasNextPage) {
        break;
      }

      page++;
    }

    return List<VehicleDto>.unmodifiable(
      vehicles.values,
    );
  }

  // Mengambil detail satu kendaraan.
  Future<VehicleDto> getById(
    int id, {
    CancelToken? cancelToken,
  }) async {
    final response = await apiClient.get<dynamic>(
      ApiEndpoints.vehicleDetail(id),
      cancelToken: cancelToken,
    );

    return ApiResponseParser.parseObject<VehicleDto>(
      response,
      fromJson: VehicleDto.fromJson,
    ).requireData();
  }

  // Memvalidasi request sebelum dikirim.
  void _validateRequest(VehicleRequestDto request) {
    final errors = request.validate();

    if (errors.isNotEmpty) {
      throw ArgumentError(errors.values.first);
    }
  }

  // Menambahkan kendaraan baru ke database backend.
  Future<VehicleDto> create(
    VehicleRequestDto request, {
    CancelToken? cancelToken,
  }) async {
    _validateRequest(request);

    final response = await apiClient.post<dynamic>(
      ApiEndpoints.vehicles,
      data: request.toJson(),
      cancelToken: cancelToken,
    );

    return ApiResponseParser.parseObject<VehicleDto>(
      response,
      fromJson: VehicleDto.fromJson,
    ).requireData();
  }

  // Memperbarui kendaraan berdasarkan ID backend.
  Future<VehicleDto> update(
    int id,
    VehicleRequestDto request, {
    CancelToken? cancelToken,
  }) async {
    _validateRequest(request);

    final response = await apiClient.put<dynamic>(
      ApiEndpoints.vehicleDetail(id),
      data: request.toJson(),
      cancelToken: cancelToken,
    );

    return ApiResponseParser.parseObject<VehicleDto>(
      response,
      fromJson: VehicleDto.fromJson,
    ).requireData();
  }

  // Menghapus kendaraan dari database backend.
  Future<void> delete(
    int id, {
    CancelToken? cancelToken,
  }) async {
    final response = await apiClient.delete<dynamic>(
      ApiEndpoints.vehicleDetail(id),
      cancelToken: cancelToken,
    );

    ApiResponseParser.parseEmpty(response);
  }
}