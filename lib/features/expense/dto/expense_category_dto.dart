import '../../../core/utils/json_reader.dart';

class ExpenseCategoryDto {
  final int id;
  final String name;
  final String slug;

  const ExpenseCategoryDto({
    required this.id,
    required this.name,
    required this.slug,
  });

  // Membaca kategori pengeluaran backend
  factory ExpenseCategoryDto.fromJson(
    Map<String, dynamic> json,
  ) {
    return ExpenseCategoryDto(
      id: JsonReader.id(json, 'id'),
      name: JsonReader.string(json, 'name'),
      slug: JsonReader.string(json, 'slug'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
    };
  }
}
