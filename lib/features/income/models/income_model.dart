import '../../../core/utils/money.dart';
import '../dto/income_dto.dart';

class IncomeModel {
  final String id;
  final String platform;
  final int amountMinorUnits;
  final int tipMinorUnits;
  final int totalMinorUnits;
  final DateTime date;
  final String notes;

  // Mempertahankan kompatibilitas model sebelumnya.
  const IncomeModel({
    required this.id,
    required this.platform,
    required int amount,
    required int tip,
    required this.date,
    this.notes = '',
  }) : amountMinorUnits = amount * 100,
       tipMinorUnits = tip * 100,
       totalMinorUnits = (amount + tip) * 100;

  // Menyimpan nominal dengan presisi dua digit desimal.
  const IncomeModel.fromMinorUnits({
    required this.id,
    required this.platform,
    required this.amountMinorUnits,
    required this.tipMinorUnits,
    required this.totalMinorUnits,
    required this.date,
    this.notes = '',
  });

  // Platform yang didukung backend.
  static const platforms = [
    'Gojek',
    'Grab',
    'ShopeeFood',
    'Maxim',
    'Lainnya',
  ];

  // Mengubah nominal untuk kebutuhan tampilan.
  static num rupiahFromMinorUnits(int value) {
    return value % 100 == 0
        ? value ~/ 100
        : value / 100;
  }

  num get amount =>
      rupiahFromMinorUnits(amountMinorUnits);

  num get tip =>
      rupiahFromMinorUnits(tipMinorUnits);

  num get total =>
      rupiahFromMinorUnits(totalMinorUnits);

  Money get orderMoney =>
      Money.fromMinorUnits(amountMinorUnits);

  Money get tipMoney =>
      Money.fromMinorUnits(tipMinorUnits);

  // Menggunakan timezone Asia/Jakarta.
  static DateTime todayJakarta() {
    final now = DateTime.now().toUtc().add(
      const Duration(hours: 7),
    );

    return DateTime(
      now.year,
      now.month,
      now.day,
    );
  }

  // Mengubah enum backend menjadi label tampilan.
  static String platformLabel(String value) {
    return switch (value) {
      'gojek' => 'Gojek',
      'grab' => 'Grab',
      'shopeefood' => 'ShopeeFood',
      'maxim' => 'Maxim',
      'other' => 'Lainnya',
      _ => throw FormatException(
        'Platform API tidak dikenal: $value',
      ),
    };
  }

  // Mengubah label tampilan menjadi enum backend.
  static String platformCode(String value) {
    return switch (value) {
      'Gojek' ||
      'GoRide' ||
      'GoFood' ||
      'gojek' => 'gojek',

      'Grab' ||
      'GrabFood' ||
      'GrabBike' ||
      'grab' => 'grab',

      'ShopeeFood' ||
      'shopeefood' => 'shopeefood',

      'Maxim' ||
      'maxim' => 'maxim',

      'Lainnya' ||
      'inDrive' ||
      'other' => 'other',

      _ => throw const FormatException(
        'Platform tidak valid.',
      ),
    };
  }

  // Mengubah response API menjadi model aplikasi.
  factory IncomeModel.fromDto(IncomeDto dto) {
    return IncomeModel.fromMinorUnits(
      id: dto.id.toString(),
      platform: platformLabel(dto.platform),
      amountMinorUnits: dto.orderAmount.minorUnits,
      tipMinorUnits: dto.tipAmount.minorUnits,
      totalMinorUnits: dto.totalAmount.minorUnits,
      date: dto.incomeDate,
      notes: dto.description ?? '',
    );
  }

  // Membentuk request create dan update.
  IncomeRequestDto toRequestDto() {
    return IncomeRequestDto(
      platform: platformCode(platform),
      orderAmount: orderMoney,
      tipAmount: tipMoney,
      incomeDate: date,
      description: notes.trim().isEmpty
          ? null
          : notes.trim(),
    );
  }

  // Mempertahankan kompatibilitas JSON sebelumnya.
  factory IncomeModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final amount =
        (json['amount_minor_units'] as int?) ??
        ((json['amount'] as num) * 100).round();

    final tip =
        (json['tip_minor_units'] as int?) ??
        ((json['tip'] as num) * 100).round();

    return IncomeModel.fromMinorUnits(
      id: json['id'].toString(),
      platform: json['platform'] as String,
      amountMinorUnits: amount,
      tipMinorUnits: tip,
      totalMinorUnits:
          json['total_minor_units'] as int? ??
          amount + tip,
      date: DateTime.parse(
        json['date'] as String,
      ),
      notes: json['notes'] as String? ?? '',
    );
  }

  // Mengubah model menjadi JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'platform': platform,
      'amount': amount,
      'tip': tip,
      'amount_minor_units': amountMinorUnits,
      'tip_minor_units': tipMinorUnits,
      'total_minor_units': totalMinorUnits,
      'date': date.toIso8601String(),
      'notes': notes,
    };
  }
}