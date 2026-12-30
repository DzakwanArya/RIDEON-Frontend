import 'package:dio/dio.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_response_parser.dart';

import '../dto/dashboard_dto.dart';

/// Repository ringkasan Dashboard.
class DashboardRepository {
  final ApiClient apiClient;

  const DashboardRepository({
    required this.apiClient,
  });

  // Mengambil ringkasan Dashboard dari backend.
  Future<DashboardDto> getDashboard({
    DashboardQueryDto query =
        const DashboardQueryDto(),
    CancelToken? cancelToken,
  }) async {
    final response = await apiClient.get<dynamic>(
      ApiEndpoints.dashboard,
      queryParameters: query.toQueryParameters(),
      cancelToken: cancelToken,
    );

    return ApiResponseParser.parseObject<DashboardDto>(
      response,
      fromJson: DashboardDto.fromJson,
    ).requireData();
  }

  // Mengambil ringkasan keuangan hari ini.
  Future<DashboardDto> getTodayDashboard({
    CancelToken? cancelToken,
  }) {
    return getDashboard(
      query: DashboardQueryDto.today(),
      cancelToken: cancelToken,
    );
  }

  // Mengambil ringkasan berdasarkan rentang tanggal.
  Future<DashboardDto> getDashboardRange({
    required DateTime startDate,
    required DateTime endDate,
    CancelToken? cancelToken,
  }) {
    return getDashboard(
      query: DashboardQueryDto(
        startDate: startDate,
        endDate: endDate,
      ),
      cancelToken: cancelToken,
    );
  }
}