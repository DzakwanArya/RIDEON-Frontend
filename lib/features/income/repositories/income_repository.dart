import 'package:dio/dio.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/api_response_parser.dart';

import '../dto/income_dto.dart';
import '../models/income_model.dart';

/// Repository pendapatan melalui REST API.
class IncomeRepository {
  final ApiClient apiClient;

  IncomeRepository({required this.apiClient});

  // Mengambil seluruh halaman transaksi pendapatan.
  Future<List<IncomeModel>> getAll({CancelToken? cancelToken}) async {
    final records = <int, IncomeModel>{};

    var page = 1;
    late int lastPage;

    do {
      final response = await apiClient.get<dynamic>(
        ApiEndpoints.incomes,
        queryParameters: {'page': page, 'per_page': 100},
        cancelToken: cancelToken,
      );

      final result = ApiResponseParser.parsePaginated<IncomeDto>(
        response,
        fromJson: IncomeDto.fromJson,
      );

      // Memastikan pagination sesuai request.
      if (result.meta.currentPage != page) {
        throw ApiException.invalidResponse();
      }

      // Mencegah duplikasi data berdasarkan ID.
      for (final dto in result.data) {
        records[dto.id] = IncomeModel.fromDto(dto);
      }

      lastPage = result.meta.lastPage;

      page++;
    } while (page <= lastPage);

    return records.values.toList();
  }

  // Mengambil detail transaksi berdasarkan ID backend.
  Future<IncomeModel> getById(String id, {CancelToken? cancelToken}) async {
    final incomeId = _id(id);

    final response = await apiClient.get<dynamic>(
      ApiEndpoints.incomeDetail(incomeId),
      cancelToken: cancelToken,
    );

    final income = _parseIncome(response);

    // Memastikan response sesuai transaksi yang diminta.
    if (int.tryParse(income.id) != incomeId) {
      throw ApiException.invalidResponse();
    }

    return income;
  }

  // Menambahkan pendapatan dan tip customer.
  Future<IncomeModel> create(
    IncomeModel income, {
    CancelToken? cancelToken,
  }) async {
    final response = await apiClient.post<dynamic>(
      ApiEndpoints.incomes,
      data: income.toRequestDto().toJson(),
      cancelToken: cancelToken,
    );

    return _parseIncome(response);
  }

  // Memperbarui transaksi pendapatan.
  Future<IncomeModel> update(
    IncomeModel income, {
    CancelToken? cancelToken,
  }) async {
    final incomeId = _id(income.id);

    final response = await apiClient.put<dynamic>(
      ApiEndpoints.incomeDetail(incomeId),
      data: income.toRequestDto().toJson(),
      cancelToken: cancelToken,
    );

    final updated = _parseIncome(response);

    // Memastikan transaksi yang diperbarui sesuai ID.
    if (int.tryParse(updated.id) != incomeId) {
      throw ApiException.invalidResponse();
    }

    return updated;
  }

  // Menghapus transaksi pendapatan.
  Future<void> delete(String id, {CancelToken? cancelToken}) async {
    final response = await apiClient.delete<dynamic>(
      ApiEndpoints.incomeDetail(_id(id)),
      cancelToken: cancelToken,
    );

    ApiResponseParser.parseEmpty(response);
  }

  // Mengubah response backend menjadi model.
  IncomeModel _parseIncome(Response<dynamic> response) {
    final dto = ApiResponseParser.parseObject<IncomeDto>(
      response,
      fromJson: IncomeDto.fromJson,
    ).requireData();

    return IncomeModel.fromDto(dto);
  }

  // Memvalidasi ID transaksi.
  int _id(String value) {
    final id = int.tryParse(value);

    if (id == null || id <= 0) {
      throw const FormatException('ID pendapatan tidak valid.');
    }

    return id;
  }
}
