import 'package:intl/intl.dart';

class DashboardSummary {
  final num income;
  final num expense;
  final num tips;

  final int? incomeMinorUnits;
  final int? expenseMinorUnits;
  final int? tipMinorUnits;

  final String? vehicleName;
  final DateTime? nextServiceDate;

  const DashboardSummary({
    required this.income,
    required this.expense,
    required this.tips,
    this.incomeMinorUnits,
    this.expenseMinorUnits,
    this.tipMinorUnits,
    this.vehicleName,
    this.nextServiceDate,
  });

  // Kondisi awal ringkasan Dashboard.
  const DashboardSummary.empty()
    : income = 0,
      expense = 0,
      tips = 0,
      incomeMinorUnits = 0,
      expenseMinorUnits = 0,
      tipMinorUnits = 0,
      vehicleName = null,
      nextServiceDate = null;

  // Menghitung total pemasukan.
  int get _totalMinorUnits =>
      (incomeMinorUnits ?? (income * 100).round()) +
      (tipMinorUnits ?? (tips * 100).round());

  // Mengambil nominal pengeluaran secara presisi.
  int get _expenseMinorUnits =>
      expenseMinorUnits ??
      (expense * 100).round();

  // Mengubah satuan perseratus menjadi rupiah.
  num _toRupiah(int value) {
    return value % 100 == 0
        ? value ~/ 100
        : value / 100;
  }

  num get totalIncome =>
      _toRupiah(_totalMinorUnits);

  // Menghitung pendapatan bersih.
  num get netIncome =>
      _toRupiah(
        _totalMinorUnits -
            _expenseMinorUnits,
      );

  // Memeriksa ketersediaan kendaraan.
  bool get hasVehicle =>
      vehicleName != null &&
      vehicleName!.isNotEmpty;

  // Menghitung sisa hari menuju jadwal servis.
  int? get remainingServiceDays {
    final serviceDate = nextServiceDate;

    if (serviceDate == null) {
      return null;
    }

    final now = DateTime.now().toUtc().add(
      const Duration(hours: 7),
    );

    final today = DateTime.utc(
      now.year,
      now.month,
      now.day,
    );

    final target = DateTime.utc(
      serviceDate.year,
      serviceDate.month,
      serviceDate.day,
    );

    return target.difference(today).inDays;
  }

  // Menentukan status jadwal servis.
  String get serviceStatus {
    final days = remainingServiceDays;

    if (days == null) {
      return 'Belum diatur';
    }

    if (days < 0) {
      return 'Terlambat ${days.abs()} hari';
    }

    if (days == 0) {
      return 'Hari ini';
    }

    return '$days Hari';
  }

  // Menampilkan nominal dalam format rupiah.
  static String formatCurrency(num amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits:
          amount % 1 == 0 ? 0 : 2,
    ).format(amount);
  }
}