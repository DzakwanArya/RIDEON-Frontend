import '../../../core/utils/json_reader.dart';

/// Data kendaraan dari backend RIDEON.
class VehicleDto {
  final int id;
  final String brand;
  final String model;
  final String plateNumber;
  final int? productionYear;

  const VehicleDto({
    required this.id,
    required this.brand,
    required this.model,
    required this.plateNumber,
    this.productionYear,
  });

  // Nama lengkap kendaraan.
  String get name => '$brand $model';

  String get yearLabel =>
      productionYear?.toString() ?? 'Tidak diketahui';

  // Membaca informasi kendaraan dari API.
  factory VehicleDto.fromJson(Map<String, dynamic> json) {
    if (!json.containsKey('production_year')) {
      throw const FormatException(
        'Data production_year tidak tersedia.',
      );
    }

    return VehicleDto(
      id: JsonReader.id(json, 'id'),
      brand: JsonReader.string(json, 'brand'),
      model: JsonReader.string(json, 'model'),
      plateNumber: JsonReader.string(
        json,
        'plate_number',
      ),
      productionYear: json['production_year'] == null
          ? null
          : JsonReader.integer(
              json,
              'production_year',
            ),
    );
  }

  // Mengubah data kendaraan menjadi JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'brand': brand,
      'model': model,
      'plate_number': plateNumber,
      'production_year': productionYear,
    };
  }
}

/// Request tambah dan edit kendaraan.
class VehicleRequestDto {
  final String brand;
  final String model;
  final String plateNumber;
  final int? productionYear;

  const VehicleRequestDto({
    required this.brand,
    required this.model,
    required this.plateNumber,
    this.productionYear,
  });

  // Memvalidasi data sesuai kontrak backend.
  Map<String, String> validate() {
    final errors = <String, String>{};

    final normalizedBrand = brand.trim();
    final normalizedModel = model.trim();
    final normalizedPlate = plateNumber.trim();

    final currentYear = DateTime.now()
        .toUtc()
        .add(const Duration(hours: 7))
        .year;

    if (normalizedBrand.isEmpty) {
      errors['brand'] = 'Merek kendaraan wajib diisi.';
    } else if (normalizedBrand.runes.length > 100) {
      errors['brand'] = 'Merek maksimal 100 karakter.';
    }

    if (normalizedModel.isEmpty) {
      errors['model'] = 'Model kendaraan wajib diisi.';
    } else if (normalizedModel.runes.length > 100) {
      errors['model'] = 'Model maksimal 100 karakter.';
    }

    if (normalizedPlate.isEmpty) {
      errors['plate_number'] = 'Nomor polisi wajib diisi.';
    } else if (normalizedPlate.runes.length > 20) {
      errors['plate_number'] =
          'Nomor polisi maksimal 20 karakter.';
    }

    final year = productionYear;

    if (year != null && (year < 1900 || year > currentYear)) {
      errors['production_year'] =
          'Tahun produksi harus antara 1900 dan $currentYear.';
    }

    return errors;
  }

  bool get isValid => validate().isEmpty;

  // Membuat payload yang dikirim ke backend.
  Map<String, dynamic> toJson() {
    return {
      'brand': brand.trim(),
      'model': model.trim(),
      'plate_number': plateNumber.trim().toUpperCase(),
      'production_year': productionYear,
    };
  }
}