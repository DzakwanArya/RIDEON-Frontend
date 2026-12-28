import 'package:flutter/material.dart';

import '../models/expense_model.dart';
import '../repositories/expense_repository.dart';

class ExpenseProvider extends ChangeNotifier {
  final ExpenseRepository _repository;

  ExpenseProvider({
    ExpenseRepository? repository,
  }) : _repository = repository ?? ExpenseRepository();

  List<ExpenseModel> _transactions = [];

  bool _isLoading = false;
  bool _isSaving = false;
  bool _hasLoaded = false;
  bool _disposed = false;

  String? _error;

  List<ExpenseModel> get transactions =>
      List.unmodifiable(_transactions);

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get hasLoaded => _hasLoaded;
  String? get error => _error;

  // Mengambil pengeluaran hari ini.
  List<ExpenseModel> get todayTransactions {
    final now = DateTime.now();

    return _transactions.where((item) {
      return DateUtils.isSameDay(item.date, now);
    }).toList();
  }

  int get todayExpense => todayTransactions.fold<int>(
    0,
    (total, item) => total + item.amount,
  );

  int get totalExpense => _transactions.fold<int>(
    0,
    (total, item) => total + item.amount,
  );

  int get totalTransactions => _transactions.length;

  // Menghitung pengeluaran berdasarkan kategori.
  Map<String, int> get expenseByCategory {
    final result = <String, int>{};

    for (final item in _transactions) {
      result.update(
        item.category,
        (value) => value + item.amount,
        ifAbsent: () => item.amount,
      );
    }

    return result;
  }

  // Menghindari notifikasi setelah provider ditutup.
  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  void _sortTransactions(List<ExpenseModel> items) {
    items.sort((a, b) => b.date.compareTo(a.date));
  }

  // Memuat transaksi dari penyimpanan lokal.
  Future<void> loadTransactions() async {
    if (_isLoading || _isSaving || _disposed) return;

    _isLoading = true;
    _error = null;
    _notify();

    try {
      final items = await _repository.getAll();

      _sortTransactions(items);

      _transactions = items;
      _hasLoaded = true;
    } catch (_) {
      _error = 'Gagal memuat data pengeluaran.';
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  // Menyimpan perubahan sebelum memperbarui state.
  Future<bool> _saveTransactions(
    List<ExpenseModel> items,
  ) async {
    if (_isSaving ||
        _isLoading ||
        !_hasLoaded ||
        _disposed) {
      return false;
    }

    _isSaving = true;
    _error = null;
    _notify();

    try {
      _sortTransactions(items);

      await _repository.saveAll(items);

      _transactions = items;

      return true;
    } catch (_) {
      _error = 'Gagal menyimpan perubahan pengeluaran.';

      return false;
    } finally {
      _isSaving = false;
      _notify();
    }
  }

  bool _isValid(ExpenseModel expense) {
    return expense.amount > 0 &&
        ExpenseModel.categories.contains(expense.category);
  }

  // Menambahkan pengeluaran baru.
  Future<bool> addExpense(ExpenseModel expense) async {
    if (!_isValid(expense)) return false;

    if (_transactions.any(
      (item) => item.id == expense.id,
    )) {
      return false;
    }

    return _saveTransactions([
      ..._transactions,
      expense,
    ]);
  }

  // Memperbarui pengeluaran.
  Future<bool> updateExpense(ExpenseModel expense) async {
    if (!_isValid(expense)) return false;

    if (!_transactions.any(
      (item) => item.id == expense.id,
    )) {
      return false;
    }

    final updated = _transactions.map((item) {
      return item.id == expense.id ? expense : item;
    }).toList();

    return _saveTransactions(updated);
  }

  // Menghapus pengeluaran berdasarkan ID.
  Future<bool> deleteExpense(String id) async {
    if (!_transactions.any((item) => item.id == id)) {
      return false;
    }

    final updated = _transactions.where((item) {
      return item.id != id;
    }).toList();

    return _saveTransactions(updated);
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}