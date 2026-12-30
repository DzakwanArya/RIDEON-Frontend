import 'package:dio/dio.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_response_parser.dart';

import '../dto/financial_report_dto.dart';

/// Repository laporan keuangan RIDEON.
class FinancialReportRepository {
  final ApiClient apiClient;

  const FinancialReportRepository({
    required this.apiClient,
  });

  // Mengambil laporan keuangan dari backend.
  Future<FinancialReportDto> getReport(
    FinancialReportQueryDto query, {
    CancelToken? cancelToken,
  }) async {
    final response = await apiClient.get<dynamic>(
      ApiEndpoints.reports,
      queryParameters: query.toQueryParameters(),
      cancelToken: cancelToken,
    );

    return ApiResponseParser.parseObject<FinancialReportDto>(
      response,
      fromJson: FinancialReportDto.fromJson,
    ).requireData();
  }

  // Mengambil laporan harian.
  Future<FinancialReportDto> getDailyReport({
    DateTime? date,
    CancelToken? cancelToken,
  }) {
    return getReport(
      FinancialReportQueryDto.daily(
        date: date,
      ),
      cancelToken: cancelToken,
    );
  }

  // Mengambil laporan mingguan.
  Future<FinancialReportDto> getWeeklyReport({
    DateTime? date,
    CancelToken? cancelToken,
  }) {
    return getReport(
      FinancialReportQueryDto.weekly(
        date: date,
      ),
      cancelToken: cancelToken,
    );
  }

  // Mengambil laporan bulanan.
  Future<FinancialReportDto> getMonthlyReport({
    DateTime? date,
    CancelToken? cancelToken,
  }) {
    return getReport(
      FinancialReportQueryDto.monthly(
        date: date,
      ),
      cancelToken: cancelToken,
    );
  }

  // Mengambil laporan berdasarkan rentang tanggal.
  Future<FinancialReportDto> getCustomReport({
    required DateTime startDate,
    required DateTime endDate,
    CancelToken? cancelToken,
  }) {
    return getReport(
      FinancialReportQueryDto.custom(
        startDate: startDate,
        endDate: endDate,
      ),
      cancelToken: cancelToken,
    );
  }
}