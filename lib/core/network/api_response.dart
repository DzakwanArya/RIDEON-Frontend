class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;

  const ApiResponse({
    required this.success,
    required this.message,
    this.data,
  });

  // Memeriksa ketersediaan data
  bool get hasData => data != null;

  // Mengambil data yang wajib tersedia
  T requireData() {
    final value = data;

    if (value == null) {
      throw const FormatException(
        'Data response tidak tersedia.',
      );
    }

    return value;
  }
}
