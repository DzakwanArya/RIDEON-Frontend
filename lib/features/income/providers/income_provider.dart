import 'package:flutter/material.dart';

import '../models/income_model.dart';
import '../repositories/income_repository.dart';

class IncomeProvider extends ChangeNotifier {
  final IncomeRepository _repository;

  IncomeProvider({
    IncomeRepository? repository,
  }) : _repository = repository ?? IncomeRepository();

  List<IncomeModel> _transactions = [];

  bool _isLoading = false;
  bool _isSaving = false;
  bool _hasLoaded = false;
  String? _error;

  List<IncomeModel> get transactions =>
      List.unmodifiable(_transactions);

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get hasLoaded => _hasLoaded;
  String? get error => _error;

  // Mengambil transaksi pada hari ini.
  List<IncomeModel> get todayTransactions {
    final now = DateTime.now();

    return _transactions.where((item) {
      return DateUtils.isSameDay(item.date, now);
    }).toList();
  }

  int get todayIncome => todayTransactions.fold<int>(
    0,
    (total, item) => total + item.amount,
  );

  int get todayTips => todayTransactions.fold<int>(
    0,
    (total, item) => total + item.tip,
  );

  int get todayTotal => todayIncome + todayTips;

  int get totalIncome => _transactions.fold<int>(
    0,
    (total, item) => total + item.amount,
  );

  int get totalTips => _transactions.fold<int>(
    0,
    (total, item) => total + item.tip,
  );

  int get totalTransactions => _transactions.length;

  // Mengurutkan transaksi terbaru.
  void _sortTransactions(List<IncomeModel> items) {
    items.sort((a, b) => b.date.compareTo(a.date));
  }

  // Memuat data dari penyimpanan lokal.
  Future<void> loadTransactions() async {
    if (_isLoading || _isSaving) return;

    _isLoading = true;
    _error = null;

    notifyListeners();

    try {
      final items = await _repository.getAll();

      _sortTransactions(items);

      _transactions = items;
      _hasLoaded = true;
    } catch (_) {
      _error = 'Gagal memuat data pendapatan.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Menyimpan perubahan sebelum memperbarui state.
  Future<bool> _saveTransactions(
    List<IncomeModel> items,
  ) async {
    if (_isSaving || _isLoading || !_hasLoaded) {
      return false;
    }

    _isSaving = true;
    _error = null;

    notifyListeners();

    try {
      _sortTransactions(items);

      await _repository.saveAll(items);

      _transactions = items;

      return true;
    } catch (_) {
      _error = 'Gagal menyimpan perubahan pendapatan.';

      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  // Menambahkan transaksi baru.
  Future<bool> addIncome(IncomeModel income) async {
    if (_transactions.any((item) => item.id == income.id)) {
      return false;
    }

    return _saveTransactions([
      ..._transactions,
      income,
    ]);
  }

  // Memperbarui transaksi berdasarkan ID.
  Future<bool> updateIncome(IncomeModel income) async {
    if (!_transactions.any((item) => item.id == income.id)) {
      return false;
    }

    final updated = _transactions.map((item) {
      return item.id == income.id ? income : item;
    }).toList();

    return _saveTransactions(updated);
  }

  // Menghapus transaksi berdasarkan ID.
  Future<bool> deleteIncome(String id) async {
    final updated = _transactions.where((item) {
      return item.id != id;
    }).toList();

    return _saveTransactions(updated);
  }
}