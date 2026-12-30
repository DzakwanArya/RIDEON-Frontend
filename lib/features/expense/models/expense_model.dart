import '../../../core/utils/money.dart';

import '../dto/expense_dto.dart';

class ExpenseModel {
  final String id;
  final int? categoryId;
  final String category;
  final String? categorySlug;

  final int amountMinorUnits;

  final DateTime date;
  final String notes;

  // Kompatibilitas kategori pada UI sebelumnya.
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

  // Mempertahankan kompatibilitas constructor lama.
  const ExpenseModel({
    required this.id,
    this.categoryId,
    required this.category,
    this.categorySlug,
    required int amount,
    required this.date,
    this.notes = '',
  }) : amountMinorUnits = amount * 100;

  // Menyimpan nominal dengan presisi dua digit desimal.
  const ExpenseModel.fromMinorUnits({
    required this.id,
    required this.categoryId,
    required this.category,
    this.categorySlug,
    required this.amountMinorUnits,
    required this.date,
    this.notes = '',
  });

  // Mengubah satuan perseratus menjadi rupiah.
  static num rupiahFromMinorUnits(int value) {
    return value % 100 == 0
        ? value ~/ 100
        : value / 100;
  }

  num get amount =>
      rupiahFromMinorUnits(amountMinorUnits);

  Money get expenseMoney =>
      Money.fromMinorUnits(amountMinorUnits);

  // Menggunakan tanggal berdasarkan timezone Jakarta.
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

  // Mengubah response backend menjadi model.
  factory ExpenseModel.fromDto(
    ExpenseDto dto,
  ) {
    return ExpenseModel.fromMinorUnits(
      id: dto.id.toString(),
      categoryId: dto.categoryId,
      category: dto.category.name,
      categorySlug: dto.category.slug,
      amountMinorUnits: dto.amount.minorUnits,
      date: dto.expenseDate,
      notes: dto.description ?? '',
    );
  }

  // Membentuk request tambah dan edit pengeluaran.
  ExpenseRequestDto toRequestDto() {
    final selectedCategoryId = categoryId;

    if (selectedCategoryId == null ||
        selectedCategoryId <= 0) {
      throw const FormatException(
        'Kategori pengeluaran tidak valid.',
      );
    }

    return ExpenseRequestDto(
      categoryId: selectedCategoryId,
      amount: expenseMoney,
      expenseDate: date,
      description: notes.trim().isEmpty
          ? null
          : notes.trim(),
    );
  }

  // Mempertahankan kompatibilitas JSON sebelumnya.
  factory ExpenseModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final amount =
        (json['amount_minor_units'] as int?) ??
        ((json['amount'] as num) * 100).round();

    return ExpenseModel.fromMinorUnits(
      id: json['id'].toString(),
      categoryId: json['category_id'] as int?,
      category: json['category'] as String,
      categorySlug:
          json['category_slug'] as String?,
      amountMinorUnits: amount,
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
      'category_id': categoryId,
      'category': category,
      'category_slug': categorySlug,
      'amount': amount,
      'amount_minor_units': amountMinorUnits,
      'date': date.toIso8601String(),
      'notes': notes,
    };
  }
}