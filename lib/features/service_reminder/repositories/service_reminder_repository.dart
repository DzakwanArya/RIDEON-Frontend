import 'package:dio/dio.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/api_response_parser.dart';
import '../../../core/network/paginated_response.dart';

import '../dto/service_history_dto.dart';
import '../dto/service_reminder_dto.dart';

/// Repository jadwal dan riwayat servis dari REST API.
class ServiceReminderRepository {
  final ApiClient apiClient;

  const ServiceReminderRepository({
    required this.apiClient,
  });

  // Memvalidasi parameter pagination.
  void _validatePagination(
    int page,
    int perPage,
  ) {
    if (page < 1) {
      throw ArgumentError.value(page, 'page');
    }

    if (perPage < 1 || perPage > 100) {
      throw ArgumentError.value(perPage, 'perPage');
    }
  }

  // Mengambil satu halaman jadwal servis.
  Future<PaginatedResponse<ServiceReminderDto>> getPage({
    int page = 1,
    int perPage = 20,
    int? vehicleId,
    String? status,
    CancelToken? cancelToken,
  }) async {
    _validatePagination(page, perPage);

    if (vehicleId != null && vehicleId <= 0) {
      throw ArgumentError.value(
        vehicleId,
        'vehicleId',
      );
    }

    const validStatuses = {
      'upcoming',
      'due_soon',
      'due_today',
      'overdue',
    };

    if (status != null &&
        !validStatuses.contains(status)) {
      throw ArgumentError.value(
        status,
        'status',
      );
    }

    final response = await apiClient.get<dynamic>(
      ApiEndpoints.serviceReminders,
      queryParameters: {
        'page': page,
        'per_page': perPage,
        'vehicle_id': ?vehicleId,
        'status': ?status,
      },
      cancelToken: cancelToken,
    );

    return ApiResponseParser.parsePaginated<
        ServiceReminderDto>(
      response,
      fromJson: ServiceReminderDto.fromJson,
    );
  }

  // Mengambil seluruh data melalui pagination.
  Future<List<T>> _fetchAll<T>({
    required Future<PaginatedResponse<T>> Function(
      int page,
    ) fetchPage,
    required int Function(T item) getId,
  }) async {
    final items = <int, T>{};

    var page = 1;

    while (true) {
      final result = await fetchPage(page);

      if (result.meta.currentPage != page) {
        throw ApiException.invalidResponse();
      }

      for (final item in result.data) {
        items[getId(item)] = item;
      }

      if (!result.meta.hasNextPage) {
        break;
      }

      page++;
    }

    return List<T>.unmodifiable(
      items.values,
    );
  }

  // Mengambil seluruh jadwal servis.
  Future<List<ServiceReminderDto>> getAll({
    int? vehicleId,
    String? status,
    CancelToken? cancelToken,
  }) {
    return _fetchAll<ServiceReminderDto>(
      fetchPage: (page) {
        return getPage(
          page: page,
          perPage: 100,
          vehicleId: vehicleId,
          status: status,
          cancelToken: cancelToken,
        );
      },
      getId: (item) => item.id,
    );
  }

  // Mengambil detail jadwal servis.
  Future<ServiceReminderDto> getById(
    int id, {
    CancelToken? cancelToken,
  }) async {
    final response = await apiClient.get<dynamic>(
      ApiEndpoints.serviceReminderDetail(id),
      cancelToken: cancelToken,
    );

    return ApiResponseParser.parseObject<
        ServiceReminderDto>(
      response,
      fromJson: ServiceReminderDto.fromJson,
    ).requireData();
  }

  // Membuat jadwal servis baru.
  Future<ServiceReminderDto> create(
    ServiceReminderRequestDto request, {
    CancelToken? cancelToken,
  }) async {
    final response = await apiClient.post<dynamic>(
      ApiEndpoints.serviceReminders,
      data: request.toJson(),
      cancelToken: cancelToken,
    );

    return ApiResponseParser.parseObject<
        ServiceReminderDto>(
      response,
      fromJson: ServiceReminderDto.fromJson,
    ).requireData();
  }

  // Memperbarui jadwal servis.
  Future<ServiceReminderDto> update(
    int id,
    ServiceReminderRequestDto request, {
    CancelToken? cancelToken,
  }) async {
    final response = await apiClient.put<dynamic>(
      ApiEndpoints.serviceReminderDetail(id),
      data: request.toJson(),
      cancelToken: cancelToken,
    );

    return ApiResponseParser.parseObject<
        ServiceReminderDto>(
      response,
      fromJson: ServiceReminderDto.fromJson,
    ).requireData();
  }

  // Menghapus jadwal servis.
  Future<void> delete(
    int id, {
    CancelToken? cancelToken,
  }) async {
    final response = await apiClient.delete<dynamic>(
      ApiEndpoints.serviceReminderDetail(id),
      cancelToken: cancelToken,
    );

    ApiResponseParser.parseEmpty(response);
  }

  // Menyelesaikan servis dan memperbarui jadwal.
  Future<ServiceReminderDto> complete(
    int id,
    CompleteServiceRequestDto request, {
    CancelToken? cancelToken,
  }) async {
    final response = await apiClient.post<dynamic>(
      ApiEndpoints.completeService(id),
      data: request.toJson(),
      cancelToken: cancelToken,
    );

    return ApiResponseParser.parseObject<
        ServiceReminderDto>(
      response,
      fromJson: ServiceReminderDto.fromJson,
    ).requireData();
  }

  // Mengambil satu halaman riwayat servis.
  Future<PaginatedResponse<ServiceHistoryDto>>
      getHistoryPage(
    int reminderId, {
    int page = 1,
    int perPage = 20,
    CancelToken? cancelToken,
  }) async {
    _validatePagination(page, perPage);

    final response = await apiClient.get<dynamic>(
      ApiEndpoints.serviceHistory(reminderId),
      queryParameters: {
        'page': page,
        'per_page': perPage,
      },
      cancelToken: cancelToken,
    );

    return ApiResponseParser.parsePaginated<
        ServiceHistoryDto>(
      response,
      fromJson: ServiceHistoryDto.fromJson,
    );
  }

  // Mengambil seluruh riwayat servis.
  Future<List<ServiceHistoryDto>> getHistory(
    int reminderId, {
    CancelToken? cancelToken,
  }) {
    return _fetchAll<ServiceHistoryDto>(
      fetchPage: (page) {
        return getHistoryPage(
          reminderId,
          page: page,
          perPage: 100,
          cancelToken: cancelToken,
        );
      },
      getId: (item) => item.id,
    );
  }
}