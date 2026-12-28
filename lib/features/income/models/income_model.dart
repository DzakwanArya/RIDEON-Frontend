class IncomeModel {
  final String id;
  final String platform;
  final int amount;
  final int tip;
  final DateTime date;
  final String notes;

  const IncomeModel({
    required this.id,
    required this.platform,
    required this.amount,
    required this.tip,
    required this.date,
    this.notes = '',
  });

  // Menghitung pemasukan termasuk tip.
  int get total => amount + tip;

  // Mengubah JSON menjadi model pendapatan.
  factory IncomeModel.fromJson(Map<String, dynamic> json) {
    return IncomeModel(
      id: json['id'] as String,
      platform: json['platform'] as String,
      amount: (json['amount'] as num).toInt(),
      tip: (json['tip'] as num).toInt(),
      date: DateTime.parse(json['date'] as String),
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
      'date': date.toIso8601String(),
      'notes': notes,
    };
  }
}