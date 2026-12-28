import 'package:intl/intl.dart';

class DashboardSummary {
  final int income;
  final int expense;
  final int tips;
  final String? vehicleName;
  final DateTime? nextServiceDate;

  const DashboardSummary({
    required this.income,
    required this.expense,
    required this.tips,
    this.vehicleName,
    this.nextServiceDate,
  });

  // Kondisi awal sebelum pengguna memiliki transaksi.
  const DashboardSummary.empty()
      : income = 0,
        expense = 0,
        tips = 0,
        vehicleName = null,
        nextServiceDate = null;

  // Menghitung total pemasukan dan pendapatan bersih.
  int get totalIncome => income + tips;

  int get netIncome => totalIncome - expense;

  bool get hasVehicle =>
      vehicleName != null && vehicleName!.isNotEmpty;

  // Menghitung sisa hari menuju jadwal service.
  int? get remainingServiceDays {
    final serviceDate = nextServiceDate;

    if (serviceDate == null) return null;

    final now = DateTime.now();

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

  String get serviceStatus {
    final days = remainingServiceDays;

    if (days == null) return 'Belum diatur';
    if (days < 0) return 'Terlambat ${days.abs()} hari';
    if (days == 0) return 'Hari ini';

    return '$days Hari';
  }

  // Mengubah nominal menjadi format Rupiah.
  static String formatCurrency(int amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    ).format(amount);
  }
}