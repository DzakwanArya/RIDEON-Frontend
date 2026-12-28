import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/expense_model.dart';

class ExpenseRepository {
  static const String _storageKey =
      'rideon_expense_transactions';

  // Mengambil seluruh pengeluaran lokal.
  Future<List<ExpenseModel>> getAll() async {
    final preferences = await SharedPreferences.getInstance();
    final rawData = preferences.getString(_storageKey);

    if (rawData == null || rawData.isEmpty) {
      return [];
    }

    final decoded = jsonDecode(rawData) as List<dynamic>;

    return decoded.map((item) {
      return ExpenseModel.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    }).toList();
  }

  // Menyimpan seluruh pengeluaran.
  Future<void> saveAll(
    List<ExpenseModel> transactions,
  ) async {
    final preferences = await SharedPreferences.getInstance();

    final encoded = jsonEncode(
      transactions.map((item) => item.toJson()).toList(),
    );

    final success = await preferences.setString(
      _storageKey,
      encoded,
    );

    if (!success) {
      throw StateError('Gagal menyimpan pengeluaran.');
    }
  }
}