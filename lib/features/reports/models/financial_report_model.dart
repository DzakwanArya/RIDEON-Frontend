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

class ReportChartPoint {
  final String label;
  final int income;
  final int expense;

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

  // Menentukan rentang periode laporan.
  factory FinancialReportModel.fromTransactions({
    required List<IncomeModel> incomes,
    required List<ExpenseModel> expenses,
    required ReportPeriod period,
    required DateTime selectedDate,
  }) {
    final date = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
    );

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
        start = DateTime(date.year, date.month, 1);
        end = DateTime(date.year, date.month + 1, 1);
        break;
    }

    // Memfilter transaksi sesuai periode.
    bool isWithinPeriod(DateTime value) {
      final local = value.toLocal();

      return !local.isBefore(start) &&
          local.isBefore(end);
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

  // Menghitung ringkasan keuangan.
  int get totalIncome => incomes.fold<int>(
        0,
        (total, item) => total + item.amount,
      );

  int get totalTips => incomes.fold<int>(
        0,
        (total, item) => total + item.tip,
      );

  int get totalRevenue => totalIncome + totalTips;

  int get totalExpense => expenses.fold<int>(
        0,
        (total, item) => total + item.amount,
      );

  int get netIncome => totalRevenue - totalExpense;

  int get totalTransactions =>
      incomes.length + expenses.length;

  bool get isEmpty =>
      incomes.isEmpty && expenses.isEmpty;

  double get profitMargin {
    if (totalRevenue == 0) return 0;

    return netIncome / totalRevenue * 100;
  }

  DateTime get lastDate => DateTime(
        endDate.year,
        endDate.month,
        endDate.day - 1,
      );

  // Mengelompokkan pengeluaran berdasarkan kategori.
  Map<String, int> get expenseByCategory {
    final result = <String, int>{};

    for (final item in expenses) {
      result.update(
        item.category,
        (value) => value + item.amount,
        ifAbsent: () => item.amount,
      );
    }

    return _sortMap(result);
  }

  // Mengelompokkan pemasukan berdasarkan platform.
  Map<String, int> get incomeByPlatform {
    final result = <String, int>{};

    for (final item in incomes) {
      result.update(
        item.platform,
        (value) => value + item.total,
        ifAbsent: () => item.total,
      );
    }

    return _sortMap(result);
  }

  Map<String, int> _sortMap(
    Map<String, int> source,
  ) {
    final entries = source.entries.toList()
      ..sort(
        (a, b) => b.value.compareTo(a.value),
      );

    return Map.fromEntries(entries);
  }

  // Membuat data grafik arus keuangan.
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

      final income = incomes.where((item) {
        final date = item.date.toLocal();

        return !date.isBefore(current) &&
            date.isBefore(next);
      }).fold<int>(
        0,
        (total, item) => total + item.total,
      );

      final expense = expenses.where((item) {
        final date = item.date.toLocal();

        return !date.isBefore(current) &&
            date.isBefore(next);
      }).fold<int>(
        0,
        (total, item) => total + item.amount,
      );

      result.add(
        ReportChartPoint(
          label: period == ReportPeriod.weekly
              ? weekdays[current.weekday - 1]
              : current.day.toString(),
          income: income,
          expense: expense,
        ),
      );

      current = next;
    }

    return result;
  }
}