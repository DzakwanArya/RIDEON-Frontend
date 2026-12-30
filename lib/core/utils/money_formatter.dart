import 'money.dart';

/// Formatter nominal Rupiah dengan presisi tetap.
class MoneyFormatter {
  MoneyFormatter._();

  // Mengubah nominal menjadi format Rupiah.
  static String currency(
    Money money, {
    bool showDecimals = false,
  }) {
    final rawValue = money.toJson();

    final isNegative =
        rawValue.startsWith('-');

    final unsignedValue = isNegative
        ? rawValue.substring(1)
        : rawValue;

    final parts =
        unsignedValue.split('.');

    final whole = parts.first;
    final fraction = parts.length > 1
        ? parts[1]
        : '00';

    // Menambahkan pemisah ribuan.
    final formattedWhole = whole.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => '.',
    );

    final decimalPart =
        showDecimals || fraction != '00'
            ? ',$fraction'
            : '';

    final sign = isNegative ? '-' : '';

    return '${sign}Rp$formattedWhole$decimalPart';
  }
}