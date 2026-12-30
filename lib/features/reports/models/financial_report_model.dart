import '../../income/models/income_model.dart';
import '../../expense/models/expense_model.dart';

enum ReportPeriod {
  daily,
  weekly,
  monthly,
}

extension ReportPeriodExtension on ReportPeriod {
  String get label {
    switch (this) {
      case ReportPeriod.daily:
        return 'Harian';

      case ReportPeriod.weekly:
        return 'Mingguan';

      case ReportPeriod.monthly:
        return 'Bulanan';
    }
  }
}

// Model data grafik keuangan.
class ReportChartPoint {
  final String label;
  final num income;
  final num expense;

  const ReportChartPoint({
    required this.label,
    required this.income,
    required this.expense,
  });
}

class FinancialReportModel {
  final DateTime startDate;
  final DateTime endDate;

  final List<IncomeModel> incomes;
  final List<ExpenseModel> expenses;

  const FinancialReportModel({
    required this.startDate,
    required this.endDate,
    required this.incomes,
    required this.expenses,
  });

  // Mengambil tanggal tanpa informasi waktu.
  static DateTime _dateOnly(DateTime date) {
    return DateTime(
      date.year,
      date.month,
      date.day,
    );
  }

  // Menentukan rentang periode laporan.
  factory FinancialReportModel.fromTransactions({
    required List<IncomeModel> incomes,
    required List<ExpenseModel> expenses,
    required ReportPeriod period,
    required DateTime selectedDate,
  }) {
    final date = _dateOnly(selectedDate);

    late DateTime start;
    late DateTime end;

    switch (period) {
      case ReportPeriod.daily:
        start = date;
        end = DateTime(
          date.year,
          date.month,
          date.day + 1,
        );
        break;

      case ReportPeriod.weekly:
        start = DateTime(
          date.year,
          date.month,
          date.day - date.weekday + 1,
        );

        end = DateTime(
          start.year,
          start.month,
          start.day + 7,
        );
        break;

      case ReportPeriod.monthly:
        start = DateTime(
          date.year,
          date.month,
          1,
        );

        end = DateTime(
          date.year,
          date.month + 1,
          1,
        );
        break;
    }

    // Memfilter transaksi pada periode aktif.
    bool isWithinPeriod(DateTime value) {
      final transactionDate =
          _dateOnly(value);

      return !transactionDate.isBefore(start) &&
          transactionDate.isBefore(end);
    }

    return FinancialReportModel(
      startDate: start,
      endDate: end,
      incomes: List.unmodifiable(
        incomes.where(
          (item) => isWithinPeriod(item.date),
        ),
      ),
      expenses: List.unmodifiable(
        expenses.where(
          (item) => isWithinPeriod(item.date),
        ),
      ),
    );
  }

  // Menghitung pendapatan order.
  int get incomeMinorUnits {
    return incomes.fold<int>(
      0,
      (sum, item) =>
          sum + item.amountMinorUnits,
    );
  }

  // Menghitung tip customer.
  int get tipMinorUnits {
    return incomes.fold<int>(
      0,
      (sum, item) =>
          sum + item.tipMinorUnits,
    );
  }

  // Menghitung total pemasukan.
  int get revenueMinorUnits {
    return incomes.fold<int>(
      0,
      (sum, item) =>
          sum + item.totalMinorUnits,
    );
  }

  // Menghitung seluruh pengeluaran.
  int get expenseMinorUnits {
    return expenses.fold<int>(
      0,
      (sum, item) =>
          sum + item.amountMinorUnits,
    );
  }

  num get totalIncome =>
      IncomeModel.rupiahFromMinorUnits(
        incomeMinorUnits,
      );

  num get totalTips =>
      IncomeModel.rupiahFromMinorUnits(
        tipMinorUnits,
      );

  num get totalRevenue =>
      IncomeModel.rupiahFromMinorUnits(
        revenueMinorUnits,
      );

  num get totalExpense =>
      ExpenseModel.rupiahFromMinorUnits(
        expenseMinorUnits,
      );

  // Menghitung saldo bersih secara presisi.
  num get netIncome =>
      IncomeModel.rupiahFromMinorUnits(
        revenueMinorUnits -
            expenseMinorUnits,
      );

  int get totalTransactions =>
      incomes.length + expenses.length;

  bool get isEmpty =>
      incomes.isEmpty &&
      expenses.isEmpty;

  // Menghitung persentase margin.
  double get profitMargin {
    if (revenueMinorUnits == 0) {
      return 0;
    }

    return (revenueMinorUnits -
                expenseMinorUnits) /
            revenueMinorUnits *
        100;
  }

  DateTime get lastDate => DateTime(
    endDate.year,
    endDate.month,
    endDate.day - 1,
  );

  // Mengelompokkan pengeluaran per kategori.
  Map<String, int> get expenseByCategoryMinorUnits {
    final result = <String, int>{};

    for (final item in expenses) {
      result.update(
        item.category,
        (value) =>
            value + item.amountMinorUnits,
        ifAbsent: () =>
            item.amountMinorUnits,
      );
    }

    return _sortMap(result);
  }

  // Mengubah nominal kategori untuk kebutuhan tampilan.
  Map<String, num> get expenseByCategory {
    return expenseByCategoryMinorUnits.map(
      (key, value) => MapEntry(
        key,
        ExpenseModel.rupiahFromMinorUnits(
          value,
        ),
      ),
    );
  }

  // Mengelompokkan pemasukan per platform.
  Map<String, num> get incomeByPlatform {
    final result = <String, int>{};

    for (final item in incomes) {
      result.update(
        item.platform,
        (value) =>
            value + item.totalMinorUnits,
        ifAbsent: () =>
            item.totalMinorUnits,
      );
    }

    return _sortMap(result).map(
      (key, value) => MapEntry(
        key,
        IncomeModel.rupiahFromMinorUnits(
          value,
        ),
      ),
    );
  }

  // Mengurutkan kategori berdasarkan nominal.
  Map<String, int> _sortMap(
    Map<String, int> source,
  ) {
    final entries = source.entries.toList()
      ..sort(
        (a, b) =>
            b.value.compareTo(a.value),
      );

    return Map.fromEntries(entries);
  }

  // Menyiapkan grafik arus keuangan.
  List<ReportChartPoint> chartPoints(
    ReportPeriod period,
  ) {
    if (period == ReportPeriod.daily) {
      return [
        ReportChartPoint(
          label: '${startDate.day}/${startDate.month}',
          income: totalRevenue,
          expense: totalExpense,
        ),
      ];
    }

    final result = <ReportChartPoint>[];

    const weekdays = [
      'Sen',
      'Sel',
      'Rab',
      'Kam',
      'Jum',
      'Sab',
      'Min',
    ];

    DateTime current = startDate;

    while (current.isBefore(endDate)) {
      final next = DateTime(
        current.year,
        current.month,
        current.day + 1,
      );

      // Menghitung pendapatan harian.
      final income = incomes.where((item) {
        final date = _dateOnly(item.date);

        return !date.isBefore(current) &&
            date.isBefore(next);
      }).fold<int>(
        0,
        (total, item) =>
            total + item.totalMinorUnits,
      );

      // Menghitung pengeluaran harian.
      final expense = expenses.where((item) {
        final date = _dateOnly(item.date);

        return !date.isBefore(current) &&
            date.isBefore(next);
      }).fold<int>(
        0,
        (total, item) =>
            total + item.amountMinorUnits,
      );

      result.add(
        ReportChartPoint(
          label: period == ReportPeriod.weekly
              ? weekdays[current.weekday - 1]
              : current.day.toString(),

          income:
              IncomeModel.rupiahFromMinorUnits(
                income,
              ),

          expense:
              ExpenseModel.rupiahFromMinorUnits(
                expense,
              ),
        ),
      );

      current = next;
    }

    return result;
  }
}