import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../../core/network/api_exception.dart';
import '../models/income_model.dart';
import '../repositories/income_repository.dart';

class IncomeProvider extends ChangeNotifier {
  final IncomeRepository repository;

  final CancelToken _cancelToken = CancelToken();

  IncomeProvider({required this.repository});

  List<IncomeModel> _transactions = [];

  bool _isLoading = false;
  bool _isSaving = false;
  bool _hasLoaded = false;
  bool _disposed = false;

  bool _requiresReview = false;
  bool _refreshSucceeded = false;

  String? _error;

  static const String _uncertainMessage =
      'Status transaksi belum dapat dipastikan. '
      'Muat ulang daftar transaksi sebelum mencoba kembali.';

  // Mengekspos state pendapatan.
  List<IncomeModel> get transactions => List.unmodifiable(_transactions);

  bool get isLoading => _isLoading;

  bool get isSaving => _isSaving;

  bool get hasLoaded => _hasLoaded;

  String? get error => _error;

  // Memeriksa kebutuhan rekonsiliasi transaksi.
  bool get requiresReview => _requiresReview;

  bool get requiresRefresh => _requiresReview && !_refreshSucceeded;

  // Mengunci perubahan selama proses atau rekonsiliasi.
  bool get canEdit =>
      _hasLoaded && !_isLoading && !_isSaving && !_requiresReview && !_disposed;

  // Mengambil transaksi hari ini.
  List<IncomeModel> get todayTransactions {
    final today = IncomeModel.todayJakarta();

    return _transactions.where((item) {
      return DateUtils.isSameDay(item.date, today);
    }).toList();
  }

  // Menghitung pendapatan order hari ini.
  int get todayIncomeMinorUnits {
    return todayTransactions.fold<int>(
      0,
      (sum, item) => sum + item.amountMinorUnits,
    );
  }

  // Menghitung tip customer hari ini.
  int get todayTipMinorUnits {
    return todayTransactions.fold<int>(
      0,
      (sum, item) => sum + item.tipMinorUnits,
    );
  }

  // Menghitung total pemasukan hari ini.
  int get todayTotalMinorUnits {
    return todayTransactions.fold<int>(
      0,
      (sum, item) => sum + item.totalMinorUnits,
    );
  }

  num get todayIncome =>
      IncomeModel.rupiahFromMinorUnits(todayIncomeMinorUnits);

  num get todayTips => IncomeModel.rupiahFromMinorUnits(todayTipMinorUnits);

  num get todayTotal => IncomeModel.rupiahFromMinorUnits(todayTotalMinorUnits);

  // Menghitung seluruh pendapatan order.
  num get totalIncome {
    final amount = _transactions.fold<int>(
      0,
      (sum, item) => sum + item.amountMinorUnits,
    );

    return IncomeModel.rupiahFromMinorUnits(amount);
  }

  // Menghitung seluruh tip customer.
  num get totalTips {
    final amount = _transactions.fold<int>(
      0,
      (sum, item) => sum + item.tipMinorUnits,
    );

    return IncomeModel.rupiahFromMinorUnits(amount);
  }

  int get totalTransactions => _transactions.length;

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

  // Mengambil pesan error dari backend.
  String _message(Object error, String fallback) {
    if (error is ApiException) {
      const fields = [
        'platform',
        'order_amount',
        'tip_amount',
        'income_date',
        'description',
      ];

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

  // Mengunci transaksi sampai data diperiksa ulang.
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

  // Memuat transaksi pengguna dari backend.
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
      final items = await repository.getAll(cancelToken: _cancelToken);

      if (_disposed) return;

      _transactions = items;

      _sortTransactions();

      _hasLoaded = true;

      if (_requiresReview) {
        _refreshSucceeded = true;

        _error =
            'Data berhasil dimuat ulang. '
            'Periksa seluruh riwayat dan pastikan apakah '
            'transaksi sebelumnya sudah tercatat '
            'sebelum melakukan perubahan kembali.';
      } else {
        _error = null;
      }
    } catch (error) {
      if (!_disposed) {
        final message = _message(error, 'Gagal memuat data pendapatan.');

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
          _error = _message(error, 'Gagal menyimpan perubahan pendapatan.');
        }
      }

      return false;
    } finally {
      _isSaving = false;

      _notify();
    }
  }

  // Menambahkan transaksi baru ke backend.
  Future<bool> addIncome(IncomeModel income) {
    return _mutate(() async {
      final saved = await repository.create(income, cancelToken: _cancelToken);

      if (_disposed) return;

      _transactions.removeWhere((item) => item.id == saved.id);

      _transactions.add(saved);
    });
  }

  // Memperbarui transaksi yang sudah tersimpan.
  Future<bool> updateIncome(IncomeModel income) {
    return _mutate(() async {
      final saved = await repository.update(income, cancelToken: _cancelToken);

      if (_disposed) return;

      _transactions.removeWhere(
        (item) => item.id == income.id || item.id == saved.id,
      );

      _transactions.add(saved);
    });
  }

  // Menghapus transaksi dari backend.
  Future<bool> deleteIncome(String id) {
    return _mutate(() async {
      await repository.delete(id, cancelToken: _cancelToken);

      if (_disposed) return;

      _transactions.removeWhere((item) => item.id == id);
    });
  }

  // Membatalkan request ketika sesi ditutup.
  @override
  void dispose() {
    _disposed = true;

    _cancelToken.cancel('Sesi pendapatan ditutup.');

    _transactions.clear();

    super.dispose();
  }
}
