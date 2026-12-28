class ExpenseModel {
  final String id;
  final String category;
  final int amount;
  final DateTime date;
  final String notes;

  static const categories = [
    'Bensin',
    'Makan',
    'Parkir',
    'Service',
    'Pulsa & Internet',
    'Cuci Motor',
    'Cicilan Motor',
    'Lainnya',
  ];

  const ExpenseModel({
    required this.id,
    required this.category,
    required this.amount,
    required this.date,
    this.notes = '',
  });

  // Mengubah JSON menjadi model pengeluaran.
  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: json['id'] as String,
      category: json['category'] as String,
      amount: (json['amount'] as num).toInt(),
      date: DateTime.parse(json['date'] as String),
      notes: json['notes'] as String? ?? '',
    );
  }

  // Mengubah model menjadi JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'amount': amount,
      'date': date.toIso8601String(),
      'notes': notes,
    };
  }
}