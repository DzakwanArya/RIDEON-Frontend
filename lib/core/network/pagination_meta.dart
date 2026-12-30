class PaginationMeta {
  final int currentPage;
  final int perPage;
  final int total;
  final int lastPage;
  final int? from;
  final int? to;

  const PaginationMeta({
    required this.currentPage,
    required this.perPage,
    required this.total,
    required this.lastPage,
    this.from,
    this.to,
  });

  // Memeriksa halaman berikutnya
  bool get hasNextPage => currentPage < lastPage;

  // Memeriksa halaman sebelumnya
  bool get hasPreviousPage => currentPage > 1;

  bool get isFirstPage => currentPage == 1;

  bool get isLastPage => currentPage >= lastPage;

  bool get isEmpty => total == 0;

  int? get nextPage =>
      hasNextPage ? currentPage + 1 : null;

  int? get previousPage =>
      hasPreviousPage ? currentPage - 1 : null;

  // Mengubah JSON metadata dari backend
  factory PaginationMeta.fromJson(
    Map<String, dynamic> json,
  ) {
    final currentPage = _readInt(
      json,
      'current_page',
      minimum: 1,
    );

    final perPage = _readInt(
      json,
      'per_page',
      minimum: 1,
    );

    final total = _readInt(
      json,
      'total',
      minimum: 0,
    );

    final lastPage = _readInt(
      json,
      'last_page',
      minimum: 1,
    );

    final from = _readNullableInt(json, 'from');
    final to = _readNullableInt(json, 'to');

    if (perPage > 100) {
      throw const FormatException(
        'Jumlah data per halaman tidak valid.',
      );
    }

    if ((from == null) != (to == null)) {
      throw const FormatException(
        'Rentang pagination tidak valid.',
      );
    }

    if (from != null && to != null) {
      if (from > to || to > total) {
        throw const FormatException(
          'Rentang pagination tidak valid.',
        );
      }
    }

    return PaginationMeta(
      currentPage: currentPage,
      perPage: perPage,
      total: total,
      lastPage: lastPage,
      from: from,
      to: to,
    );
  }

  // Membaca integer wajib
  static int _readInt(
    Map<String, dynamic> json,
    String key, {
    required int minimum,
  }) {
    final value = json[key];

    if (value is! int || value < minimum) {
      throw FormatException(
        'Metadata $key tidak valid.',
      );
    }

    return value;
  }

  // Membaca integer nullable
  static int? _readNullableInt(
    Map<String, dynamic> json,
    String key,
  ) {
    if (!json.containsKey(key)) {
      throw FormatException(
        'Metadata $key tidak tersedia.',
      );
    }

    final value = json[key];

    if (value == null) {
      return null;
    }

    if (value is! int || value < 1) {
      throw FormatException(
        'Metadata $key tidak valid.',
      );
    }

    return value;
  }

  // Mengubah metadata menjadi JSON
  Map<String, dynamic> toJson() {
    return {
      'current_page': currentPage,
      'per_page': perPage,
      'total': total,
      'last_page': lastPage,
      'from': from,
      'to': to,
    };
  }
}
