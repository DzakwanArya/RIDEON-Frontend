import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../../core/network/api_exception.dart';

import '../dto/expense_category_dto.dart';
import '../models/expense_model.dart';
import '../repositories/expense_repository.dart';

class ExpenseProvider extends ChangeNotifier {
  final ExpenseRepository repository;

  final CancelToken _cancelToken = CancelToken();

  ExpenseProvider({required this.repository});

  List<ExpenseModel> _transactions = [];
  List<ExpenseCategoryDto> _categories = [];

  bool _isLoading = false;
  bool _isSaving = false;
  bool _hasLoaded = false;
  bool _disposed = false;

  bool _requiresReview = false;
  bool _refreshSucceeded = false;

  String? _error;

  static const String _uncertainMessage =
      'Status transaksi pengeluaran belum dapat dipastikan. '
      'Muat ulang daftar transaksi sebelum mencoba kembali.';

  // Mengekspos daftar transaksi.
  List<ExpenseModel> get transactions => List.unmodifiable(_transactions);

  // Mengekspos kategori dari backend.
  List<ExpenseCategoryDto> get categories => List.unmodifiable(_categories);

  bool get isLoading => _isLoading;

  bool get isSaving => _isSaving;

  bool get hasLoaded => _hasLoaded;

  bool get isDisposed => _disposed;

  String? get error => _error;

  bool get hasCategories => _categories.isNotEmpty;

  // Memeriksa kebutuhan rekonsiliasi transaksi.
  bool get requiresReview => _requiresReview;

  bool get requiresRefresh => _requiresReview && !_refreshSucceeded;

  // Mengunci perubahan selama proses atau rekonsiliasi.
  bool get canEdit =>
      _hasLoaded && !_isLoading && !_isSaving && !_requiresReview && !_disposed;

  bool get canCreate => canEdit && hasCategories;

  // Mengambil kategori berdasarkan ID.
  ExpenseCategoryDto? findCategory(int id) {
    for (final category in _categories) {
      if (category.id == id) {
        return category;
      }
    }

    return null;
  }

  // Mengambil transaksi pada hari ini.
  List<ExpenseModel> get todayTransactions {
    final today = ExpenseModel.todayJakarta();

    return _transactions.where((item) {
      return DateUtils.isSameDay(item.date, today);
    }).toList();
  }

  // Menghitung pengeluaran hari ini.
  int get todayExpenseMinorUnits {
    return todayTransactions.fold<int>(
      0,
      (sum, item) => sum + item.amountMinorUnits,
    );
  }

  num get todayExpense =>
      ExpenseModel.rupiahFromMinorUnits(todayExpenseMinorUnits);

  // Menghitung seluruh pengeluaran.
  int get totalExpenseMinorUnits {
    return _transactions.fold<int>(
      0,
      (sum, item) => sum + item.amountMinorUnits,
    );
  }

  num get totalExpense =>
      ExpenseModel.rupiahFromMinorUnits(totalExpenseMinorUnits);

  int get totalTransactions => _transactions.length;

  // Mengelompokkan pengeluaran berdasarkan kategori.
  Map<String, num> get expenseByCategory {
    final result = <String, int>{};

    for (final item in _transactions) {
      result.update(
        item.category,
        (value) => value + item.amountMinorUnits,
        ifAbsent: () => item.amountMinorUnits,
      );
    }

    return result.map(
      (key, value) => MapEntry(key, ExpenseModel.rupiahFromMinorUnits(value)),
    );
  }

  // Mencegah notifikasi setelah provider ditutup.
  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  // Mengurutkan transaksi terbaru.
  void _sortTransactions() {
    _transactions.sort((a, b) {
      final date = b.date.compareTo(a.date);

      if (date != 0) {
        return date;
      }

      final firstId = int.tryParse(a.id) ?? 0;
      final secondId = int.tryParse(b.id) ?? 0;

      return secondId.compareTo(firstId);
    });
  }

  // Mengubah error API menjadi pesan pengguna.
  String _message(Object error, String fallback) {
    if (error is ApiException) {
      const fields = ['category_id', 'amount', 'expense_date', 'description'];

      for (final field in fields) {
        final message = error.firstFieldError(field);

        if (message != null) {
          return message;
        }
      }

      if (error.isRateLimited) {
        final seconds = error.retryAfterSeconds;

        if (seconds != null && seconds > 0) {
          return 'Terlalu banyak permintaan. '
              'Silakan tunggu $seconds detik.';
        }
      }

      return error.message;
    }

    return fallback;
  }

  // Memeriksa kemungkinan hasil transaksi tidak pasti.
  bool _isUncertainMutation(Object error) {
    if (error is! ApiException) {
      return true;
    }

    if (error.isValidationError ||
        error.isUnauthorized ||
        error.isForbidden ||
        error.isRateLimited) {
      return false;
    }

    return true;
  }

  // Mengunci perubahan sampai transaksi diperiksa.
  void _markUncertainMutation() {
    _requiresReview = true;
    _refreshSucceeded = false;
    _error = _uncertainMessage;
  }

  // Membuka akses setelah pengguna memeriksa transaksi.
  void confirmTransactionReview() {
    if (_disposed ||
        _isLoading ||
        _isSaving ||
        !_requiresReview ||
        !_refreshSucceeded) {
      return;
    }

    _requiresReview = false;
    _refreshSucceeded = false;
    _error = null;

    _notify();
  }

  // Memuat kategori dan transaksi dari backend.
  Future<void> loadTransactions() async {
    if (_isLoading || _isSaving || _disposed) {
      return;
    }

    _isLoading = true;

    if (_requiresReview) {
      _refreshSucceeded = false;
      _error = _uncertainMessage;
    } else {
      _error = null;
    }

    _notify();

    try {
      final categoryItems = await repository.getCategories(
        cancelToken: _cancelToken,
      );

      if (_disposed) return;

      final expenseItems = await repository.getAll(cancelToken: _cancelToken);

      if (_disposed) return;

      _categories = categoryItems;
      _transactions = expenseItems;

      _sortTransactions();

      _hasLoaded = true;

      if (_requiresReview) {
        _refreshSucceeded = true;

        _error =
            'Data pengeluaran berhasil dimuat ulang. '
            'Periksa apakah transaksi sebelumnya sudah tercatat '
            'sebelum melakukan perubahan kembali.';
      } else {
        _error = null;
      }
    } catch (error) {
      if (!_disposed) {
        final message = _message(error, 'Gagal memuat data pengeluaran.');

        if (_requiresReview) {
          _refreshSucceeded = false;

          _error =
              'Status transaksi belum dapat dipastikan. '
              'Muat ulang gagal: $message';
        } else {
          _error = message;
        }
      }
    } finally {
      _isLoading = false;

      _notify();
    }
  }

  // Memvalidasi kategori dan nominal pengeluaran.
  bool _isValid(ExpenseModel expense) {
    final categoryId = expense.categoryId;

    return categoryId != null &&
        categoryId > 0 &&
        findCategory(categoryId) != null &&
        expense.amountMinorUnits > 0;
  }

  // Mengelola perubahan tanpa duplicate submission.
  Future<bool> _mutate(Future<void> Function() action) async {
    if (!canEdit) {
      return false;
    }

    // Mengunci request sebelum operasi asynchronous.
    _isSaving = true;
    _error = null;

    _notify();

    try {
      await action();

      if (_disposed) {
        return false;
      }

      _sortTransactions();

      return true;
    } catch (error) {
      if (!_disposed) {
        // Tidak mengulang request ketika hasil tidak pasti.
        if (_isUncertainMutation(error)) {
          _markUncertainMutation();
        } else {
          _error = _message(error, 'Gagal menyimpan perubahan pengeluaran.');
        }
      }

      return false;
    } finally {
      _isSaving = false;

      _notify();
    }
  }

  // Menambahkan pengeluaran baru.
  Future<bool> addExpense(ExpenseModel expense) async {
    if (!canCreate) {
      return false;
    }

    if (!_isValid(expense)) {
      _error = 'Kategori atau nominal pengeluaran tidak valid.';

      _notify();

      return false;
    }

    return _mutate(() async {
      final saved = await repository.create(expense, cancelToken: _cancelToken);

      if (_disposed) return;

      _transactions.removeWhere((item) => item.id == saved.id);

      _transactions.add(saved);
    });
  }

  // Memperbarui pengeluaran yang sudah tersedia.
  Future<bool> updateExpense(ExpenseModel expense) async {
    if (!canEdit) {
      return false;
    }

    if (!_isValid(expense)) {
      _error = 'Kategori atau nominal pengeluaran tidak valid.';

      _notify();

      return false;
    }

    final exists = _transactions.any((item) => item.id == expense.id);

    if (!exists) {
      _error = 'Transaksi tidak ditemukan.';

      _notify();

      return false;
    }

    return _mutate(() async {
      final saved = await repository.update(expense, cancelToken: _cancelToken);

      if (_disposed) return;

      _transactions.removeWhere(
        (item) => item.id == expense.id || item.id == saved.id,
      );

      _transactions.add(saved);
    });
  }

  // Menghapus pengeluaran berdasarkan ID.
  Future<bool> deleteExpense(String id) {
    return _mutate(() async {
      await repository.delete(id, cancelToken: _cancelToken);

      if (_disposed) return;

      _transactions.removeWhere((item) => item.id == id);
    });
  }

  // Membersihkan state ketika sesi pengguna berakhir.
  @override
  void dispose() {
    _disposed = true;

    _cancelToken.cancel('Sesi pengeluaran ditutup.');

    _transactions.clear();
    _categories.clear();

    super.dispose();
  }
}
