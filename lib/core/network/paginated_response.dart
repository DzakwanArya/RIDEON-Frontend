import 'pagination_meta.dart';

class PaginatedResponse<T> {
  final bool success;
  final String message;
  final List<T> data;
  final PaginationMeta meta;

  PaginatedResponse({
    required this.success,
    required this.message,
    required List<T> data,
    required this.meta,
  }) : data = List<T>.unmodifiable(data);

  // Informasi daftar data
  bool get isEmpty => data.isEmpty;

  bool get isNotEmpty => data.isNotEmpty;

  int get itemCount => data.length;

  int get totalItems => meta.total;

  // Informasi halaman
  int get currentPage => meta.currentPage;

  int get lastPage => meta.lastPage;

  bool get hasNextPage => meta.hasNextPage;

  bool get hasPreviousPage => meta.hasPreviousPage;

  int? get nextPage => meta.nextPage;

  int? get previousPage => meta.previousPage;
}
