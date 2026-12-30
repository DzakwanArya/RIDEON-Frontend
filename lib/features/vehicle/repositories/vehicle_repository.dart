import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/storage/user_storage_key.dart';

import '../models/vehicle_model.dart';

class VehicleRepository {
  final String _storageKey;

  VehicleRepository({int? userId})
    : _storageKey = UserStorageKey.forUser('vehicles', userId);

  // Mengambil kendaraan pengguna aktif.
  Future<List<VehicleModel>> getAll() async {
    final preferences = await SharedPreferences.getInstance();

    final rawData = preferences.getString(_storageKey);

    if (rawData == null || rawData.isEmpty) {
      return [];
    }

    final decoded = jsonDecode(rawData) as List<dynamic>;

    return decoded.map((item) {
      return VehicleModel.fromJson(Map<String, dynamic>.from(item as Map));
    }).toList();
  }

  // Menyimpan kendaraan dan riwayat service pengguna.
  Future<void> saveAll(List<VehicleModel> vehicles) async {
    final preferences = await SharedPreferences.getInstance();

    final encoded = jsonEncode(vehicles.map((item) => item.toJson()).toList());

    final success = await preferences.setString(_storageKey, encoded);

    if (!success) {
      throw StateError('Gagal menyimpan kendaraan.');
    }
  }
}
