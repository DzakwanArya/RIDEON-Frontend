import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/income_model.dart';

class IncomeRepository {
  static const String _storageKey = 'rideon_income_transactions';

  // Mengambil seluruh transaksi lokal.
  Future<List<IncomeModel>> getAll() async {
    final preferences = await SharedPreferences.getInstance();
    final rawData = preferences.getString(_storageKey);

    if (rawData == null || rawData.isEmpty) {
      return [];
    }

    final decoded = jsonDecode(rawData) as List<dynamic>;

    return decoded.map((item) {
      return IncomeModel.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    }).toList();
  }

  // Menyimpan seluruh transaksi lokal.
  Future<void> saveAll(List<IncomeModel> transactions) async {
    final preferences = await SharedPreferences.getInstance();

    final encoded = jsonEncode(
      transactions.map((item) => item.toJson()).toList(),
    );

    final success = await preferences.setString(
      _storageKey,
      encoded,
    );

    if (!success) {
      throw StateError('Gagal menyimpan pendapatan.');
    }
  }
}