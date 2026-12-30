import 'package:dio/dio.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/api_response_parser.dart';

import '../dto/expense_category_dto.dart';
import '../dto/expense_dto.dart';
import '../models/expense_model.dart';

class ExpenseRepository {
  final ApiClient apiClient;

  ExpenseRepository({
    required this.apiClient,
  });

  // Memuat seluruh halaman kategori pengeluaran.
  Future<List<ExpenseCategoryDto>> getCategories({
    CancelToken? cancelToken,
  }) async {
    final categories =
        <int, ExpenseCategoryDto>{};

    var page = 1;
    late int lastPage;

    do {
      final response = await apiClient.get<dynamic>(
        ApiEndpoints.expenseCategories,
        queryParameters: {
          'page': page,
          'per_page': 100,
        },
        cancelToken: cancelToken,
      );

      final result =
          ApiResponseParser.parsePaginated<
            ExpenseCategoryDto
          >(
            response,
            fromJson: ExpenseCategoryDto.fromJson,
          );

      // Memastikan halaman sesuai request.
      if (result.meta.currentPage != page) {
        throw ApiException.invalidResponse();
      }

      for (final category in result.data) {
        categories[category.id] = category;
      }

      lastPage = result.meta.lastPage;

      page++;
    } while (page <= lastPage);

    final items = categories.values.toList();

    // Mengurutkan kategori berdasarkan nama.
    items.sort(
      (a, b) => a.name.toLowerCase().compareTo(
        b.name.toLowerCase(),
      ),
    );

    return items;
  }

  // Memuat seluruh transaksi pengeluaran.
  Future<List<ExpenseModel>> getAll({
    CancelToken? cancelToken,
  }) async {
    final records =
        <int, ExpenseModel>{};

    var page = 1;
    late int lastPage;

    do {
      final response = await apiClient.get<dynamic>(
        ApiEndpoints.expenses,
        queryParameters: {
          'page': page,
          'per_page': 100,
        },
        cancelToken: cancelToken,
      );

      final result =
          ApiResponseParser.parsePaginated<
            ExpenseDto
          >(
            response,
            fromJson: ExpenseDto.fromJson,
          );

      if (result.meta.currentPage != page) {
        throw ApiException.invalidResponse();
      }

      // Mencegah duplikasi transaksi.
      for (final dto in result.data) {
        records[dto.id] =
            ExpenseModel.fromDto(dto);
      }

      lastPage = result.meta.lastPage;

      page++;
    } while (page <= lastPage);

    return records.values.toList();
  }

  // Mengambil detail satu transaksi.
  Future<ExpenseModel> getById(
    String id, {
    CancelToken? cancelToken,
  }) async {
    final response = await apiClient.get<dynamic>(
      ApiEndpoints.expenseDetail(
        _id(id),
      ),
      cancelToken: cancelToken,
    );

    return _parseExpense(response);
  }

  // Menambahkan pengeluaran ke backend.
  Future<ExpenseModel> create(
    ExpenseModel expense, {
    CancelToken? cancelToken,
  }) async {
    final response = await apiClient.post<dynamic>(
      ApiEndpoints.expenses,
      data: expense.toRequestDto().toJson(),
      cancelToken: cancelToken,
    );

    return _parseExpense(response);
  }

  // Memperbarui pengeluaran pada backend.
  Future<ExpenseModel> update(
    ExpenseModel expense, {
    CancelToken? cancelToken,
  }) async {
    final response = await apiClient.put<dynamic>(
      ApiEndpoints.expenseDetail(
        _id(expense.id),
      ),
      data: expense.toRequestDto().toJson(),
      cancelToken: cancelToken,
    );

    return _parseExpense(response);
  }

  // Menghapus transaksi pengeluaran.
  Future<void> delete(
    String id, {
    CancelToken? cancelToken,
  }) async {
    final response =
        await apiClient.delete<dynamic>(
          ApiEndpoints.expenseDetail(
            _id(id),
          ),
          cancelToken: cancelToken,
        );

    ApiResponseParser.parseEmpty(response);
  }

  // Mengubah response menjadi ExpenseModel.
  ExpenseModel _parseExpense(
    Response<dynamic> response,
  ) {
    final dto =
        ApiResponseParser.parseObject<ExpenseDto>(
          response,
          fromJson: ExpenseDto.fromJson,
        ).requireData();

    return ExpenseModel.fromDto(dto);
  }

  // Memastikan ID berupa integer positif.
  int _id(String value) {
    final id = int.tryParse(value);

    if (id == null || id <= 0) {
      throw const FormatException(
        'ID pengeluaran tidak valid.',
      );
    }

    return id;
  }
}