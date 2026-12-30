import '../../../core/utils/json_reader.dart';
import '../../../core/utils/money.dart';
import 'expense_category_dto.dart';

// Data pengeluaran dari backend
class ExpenseDto {
  final int id;
  final int categoryId;
  final Money amount;
  final DateTime expenseDate;
  final String? description;
  final ExpenseCategoryDto category;

  const ExpenseDto({
    required this.id,
    required this.categoryId,
    required this.amount,
    required this.expenseDate,
    required this.category,
    this.description,
  });

  factory ExpenseDto.fromJson(
    Map<String, dynamic> json,
  ) {
    final categoryId = JsonReader.id(
      json,
      'category_id',
    );

    final category = ExpenseCategoryDto.fromJson(
      JsonReader.object(json, 'category'),
    );

    if (category.id != categoryId) {
      throw const FormatException(
        'Kategori pengeluaran tidak sesuai.',
      );
    }

    return ExpenseDto(
      id: JsonReader.id(json, 'id'),
      categoryId: categoryId,
      amount: Money.fromJson(json['amount']),
      expenseDate: JsonReader.date(json, 'expense_date'),
      description: JsonReader.nullableString(
        json,
        'description',
      ),
      category: category,
    );
  }
}

// Request tambah dan edit pengeluaran
class ExpenseRequestDto {
  final int categoryId;
  final Money amount;
  final DateTime expenseDate;
  final String? description;

  const ExpenseRequestDto({
    required this.categoryId,
    required this.amount,
    required this.expenseDate,
    this.description,
  });

  Map<String, dynamic> toJson() {
    return {
      'category_id': categoryId,
      'amount': amount.toJson(),
      'expense_date': JsonReader.formatDate(expenseDate),
      'description': description,
    };
  }
}
