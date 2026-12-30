import 'package:flutter/foundation.dart';

/// Representasi nominal dengan presisi tetap.
class Money {
  final int minorUnits;

  const Money.fromMinorUnits(this.minorUnits);

  static const Money zero =
      Money.fromMinorUnits(0);

  // Menentukan batas integer yang dapat direpresentasikan.
  static final BigInt _maximumMinorUnits =
      BigInt.parse(
        kIsWeb
            ? '9007199254740991'
            : '9223372036854775807',
      );

  // Memastikan nominal tidak mengalami overflow.
  static int _checkedMinorUnits(BigInt value) {
    if (value.abs() > _maximumMinorUnits) {
      throw const FormatException(
        'Nominal melebihi kapasitas penyimpanan aplikasi.',
      );
    }

    return value.toInt();
  }

  // Mengubah rupiah menjadi satuan perseratus.
  factory Money.fromRupiah(int rupiah) {
    final value =
        BigInt.from(rupiah) * BigInt.from(100);

    return Money.fromMinorUnits(
      _checkedMinorUnits(value),
    );
  }

  // Membaca decimal string dari backend.
  factory Money.fromJson(dynamic value) {
    if (value is! String) {
      throw const FormatException(
        'Nominal harus berupa decimal string.',
      );
    }

    final match = RegExp(
      r'^(-?)(\d+)\.(\d{2})$',
    ).firstMatch(value);

    if (match == null) {
      throw const FormatException(
        'Format nominal tidak valid.',
      );
    }

    final negative =
        match.group(1) == '-';

    final whole =
        BigInt.parse(match.group(2)!);

    final fraction =
        BigInt.parse(match.group(3)!);

    final amount =
        whole * BigInt.from(100) + fraction;

    final signedAmount =
        negative ? -amount : amount;

    return Money.fromMinorUnits(
      _checkedMinorUnits(signedAmount),
    );
  }

  bool get isZero => minorUnits == 0;

  bool get isNegative => minorUnits < 0;

  bool get isPositive => minorUnits > 0;

  // Konversi untuk kebutuhan visualisasi grafik.
  double get rupiah => minorUnits / 100;

  // Mengambil rupiah tanpa pecahan.
  int get wholeRupiah {
    if (minorUnits % 100 != 0) {
      throw StateError(
        'Nominal memiliki pecahan rupiah.',
      );
    }

    return minorUnits ~/ 100;
  }

  // Menjumlahkan nominal dengan pemeriksaan overflow.
  Money operator +(Money other) {
    final result =
        BigInt.from(minorUnits) +
        BigInt.from(other.minorUnits);

    return Money.fromMinorUnits(
      _checkedMinorUnits(result),
    );
  }

  // Mengurangi nominal dengan pemeriksaan overflow.
  Money operator -(Money other) {
    final result =
        BigInt.from(minorUnits) -
        BigInt.from(other.minorUnits);

    return Money.fromMinorUnits(
      _checkedMinorUnits(result),
    );
  }

  // Mengubah nominal menjadi decimal string.
  String toJson() {
    final absolute =
        BigInt.from(minorUnits).abs();

    final whole =
        absolute ~/ BigInt.from(100);

    final fraction =
        (absolute % BigInt.from(100))
            .toString()
            .padLeft(2, '0');

    final sign =
        isNegative ? '-' : '';

    return '$sign$whole.$fraction';
  }

  @override
  bool operator ==(Object other) {
    return other is Money &&
        other.minorUnits == minorUnits;
  }

  @override
  int get hashCode => minorUnits.hashCode;

  @override
  String toString() => toJson();
}