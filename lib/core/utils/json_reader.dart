class JsonReader {
  JsonReader._();

  // Membaca string wajib
  static String string(
    Map<String, dynamic> json,
    String key,
  ) {
    final value = json[key];

    if (value is! String) {
      throw FormatException('$key harus berupa string.');
    }

    return value;
  }

  // Membaca string opsional
  static String? nullableString(
    Map<String, dynamic> json,
    String key,
  ) {
    if (json[key] == null) return null;

    return string(json, key);
  }

  // Membaca integer
  static int integer(
    Map<String, dynamic> json,
    String key,
  ) {
    final value = json[key];

    if (value is! int) {
      throw FormatException('$key harus berupa integer.');
    }

    return value;
  }

  // Membaca ID resource
  static int id(
    Map<String, dynamic> json,
    String key,
  ) {
    final value = integer(json, key);

    if (value <= 0) {
      throw FormatException('$key harus positif.');
    }

    return value;
  }

  // Membaca boolean
  static bool boolean(
    Map<String, dynamic> json,
    String key,
  ) {
    final value = json[key];

    if (value is! bool) {
      throw FormatException('$key harus berupa boolean.');
    }

    return value;
  }

  // Membaca object JSON
  static Map<String, dynamic> object(
    Map<String, dynamic> json,
    String key,
  ) {
    final value = json[key];

    if (value is! Map<String, dynamic>) {
      throw FormatException('$key harus berupa object.');
    }

    return value;
  }

  // Membaca daftar object JSON
  static List<T> list<T>(
    Map<String, dynamic> json,
    String key,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final value = json[key];

    if (value is! List) {
      throw FormatException('$key harus berupa list.');
    }

    return List<T>.unmodifiable(
      value.map((item) {
        if (item is! Map<String, dynamic>) {
          throw FormatException('$key memiliki item tidak valid.');
        }

        return fromJson(item);
      }),
    );
  }

  // Membaca tanggal kalender
  static DateTime date(
    Map<String, dynamic> json,
    String key,
  ) {
    final value = string(json, key);
    final parsed = DateTime.tryParse(value);

    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value) ||
        parsed == null ||
        formatDate(parsed) != value) {
      throw FormatException('$key memiliki tanggal tidak valid.');
    }

    return parsed;
  }

  // Membaca timestamp backend
  static DateTime? nullableTimestamp(
    Map<String, dynamic> json,
    String key,
  ) {
    final value = nullableString(json, key);

    if (value == null) return null;

    final parsed = DateTime.tryParse(value);

    if (parsed == null ||
        !RegExp(r'(Z|[+-]\d{2}:\d{2})$').hasMatch(value)) {
      throw FormatException('$key memiliki timestamp tidak valid.');
    }

    return parsed.toUtc();
  }

  // Format tanggal sesuai kontrak API
  static String formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }
}
