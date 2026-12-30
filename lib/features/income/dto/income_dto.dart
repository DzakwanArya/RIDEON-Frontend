import '../../../core/utils/json_reader.dart';
import '../../../core/utils/money.dart';

// Data pendapatan dari backend
class IncomeDto {
  final int id;
  final String platform;
  final Money orderAmount;
  final Money tipAmount;
  final Money totalAmount;
  final DateTime incomeDate;
  final String? description;

  const IncomeDto({
    required this.id,
    required this.platform,
    required this.orderAmount,
    required this.tipAmount,
    required this.totalAmount,
    required this.incomeDate,
    this.description,
  });

  factory IncomeDto.fromJson(
    Map<String, dynamic> json,
  ) {
    return IncomeDto(
      id: JsonReader.id(json, 'id'),
      platform: JsonReader.string(json, 'platform'),
      orderAmount: Money.fromJson(json['order_amount']),
      tipAmount: Money.fromJson(json['tip_amount']),
      totalAmount: Money.fromJson(json['total_amount']),
      incomeDate: JsonReader.date(json, 'income_date'),
      description: JsonReader.nullableString(
        json,
        'description',
      ),
    );
  }
}

// Request tambah dan edit pendapatan
class IncomeRequestDto {
  final String platform;
  final Money orderAmount;
  final Money tipAmount;
  final DateTime incomeDate;
  final String? description;

  const IncomeRequestDto({
    required this.platform,
    required this.orderAmount,
    required this.tipAmount,
    required this.incomeDate,
    this.description,
  });

  Map<String, dynamic> toJson() {
    return {
      'platform': platform,
      'order_amount': orderAmount.toJson(),
      'tip_amount': tipAmount.toJson(),
      'income_date': JsonReader.formatDate(incomeDate),
      'description': description,
    };
  }
}
