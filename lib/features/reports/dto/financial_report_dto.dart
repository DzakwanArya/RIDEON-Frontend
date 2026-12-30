import '../../../core/utils/json_reader.dart';
import '../../../core/utils/money.dart';

/// Periode laporan keuangan REST API.
enum ReportApiPeriod {
  daily,
  weekly,
  monthly,
  custom,
}

// Informasi periode laporan.
extension ReportApiPeriodExtension on ReportApiPeriod {
  String get apiValue => name;

  String get label {
    switch (this) {
      case ReportApiPeriod.daily:
        return 'Harian';

      case ReportApiPeriod.weekly:
        return 'Mingguan';

      case ReportApiPeriod.monthly:
        return 'Bulanan';

      case ReportApiPeriod.custom:
        return 'Rentang Tanggal';
    }
  }
}

/// Data grafik keuangan per tanggal.
class FinancialSeriesDto {
  final DateTime date;
  final Money totalIncome;
  final Money totalExpense;
  final Money netIncome;

  const FinancialSeriesDto({
    required this.date,
    required this.totalIncome,
    required this.totalExpense,
    required this.netIncome,
  });

  // Membaca satu titik grafik dari backend.
  factory FinancialSeriesDto.fromJson(
    Map<String, dynamic> json,
  ) {
    return FinancialSeriesDto(
      date: JsonReader.date(
        json,
        'date',
      ),
      totalIncome: Money.fromJson(
        json['total_income'],
      ),
      totalExpense: Money.fromJson(
        json['total_expense'],
      ),
      netIncome: Money.fromJson(
        json['net_income'],
      ),
    );
  }

  // Memeriksa kondisi keuangan pada tanggal ini.
  bool get isProfit => netIncome.isPositive;

  bool get isLoss => netIncome.isNegative;
}

/// Ringkasan laporan keuangan dari backend.
class FinancialReportDto {
  final String period;

  final DateTime startDate;
  final DateTime endDate;

  final Money totalOrderIncome;
  final Money totalTip;
  final Money totalIncome;
  final Money totalExpense;
  final Money netIncome;

  final List<FinancialSeriesDto> series;

  FinancialReportDto({
    required this.period,
    required this.startDate,
    required this.endDate,
    required this.totalOrderIncome,
    required this.totalTip,
    required this.totalIncome,
    required this.totalExpense,
    required this.netIncome,
    required List<FinancialSeriesDto> series,
  }) : series = List.unmodifiable(series);

  // Membaca ringkasan laporan.
  factory FinancialReportDto.fromJson(
    Map<String, dynamic> json,
  ) {
    final period = JsonReader.string(
      json,
      'period',
    );

    final validPeriods = ReportApiPeriod.values.map(
      (item) => item.apiValue,
    );

    if (!validPeriods.contains(period)) {
      throw const FormatException(
        'Periode laporan tidak valid.',
      );
    }

    return FinancialReportDto(
      period: period,
      startDate: JsonReader.date(
        json,
        'start_date',
      ),
      endDate: JsonReader.date(
        json,
        'end_date',
      ),
      totalOrderIncome: Money.fromJson(
        json['total_order_income'],
      ),
      totalTip: Money.fromJson(
        json['total_tip'],
      ),
      totalIncome: Money.fromJson(
        json['total_income'],
      ),
      totalExpense: Money.fromJson(
        json['total_expense'],
      ),
      netIncome: Money.fromJson(
        json['net_income'],
      ),
      series: JsonReader.list(
        json,
        'series',
        FinancialSeriesDto.fromJson,
      ),
    );
  }

  // Mengambil jenis periode laporan.
  ReportApiPeriod get reportPeriod {
    return ReportApiPeriod.values.firstWhere(
      (item) => item.apiValue == period,
    );
  }

  String get periodLabel =>
      reportPeriod.label;

  // Memeriksa kondisi laporan.
  bool get isProfit => netIncome.isPositive;

  bool get isLoss => netIncome.isNegative;

  bool get isBreakEven => netIncome.isZero;

  bool get hasTransactions =>
      !totalIncome.isZero ||
      !totalExpense.isZero;

  // Menghitung persentase pendapatan bersih untuk UI.
  double get profitMargin {
    if (totalIncome.isZero) return 0;

    return netIncome.minorUnits /
        totalIncome.minorUnits *
        100;
  }
}

/// Parameter request laporan keuangan.
class FinancialReportQueryDto {
  final ReportApiPeriod period;

  final DateTime? date;
  final DateTime? startDate;
  final DateTime? endDate;

  const FinancialReportQueryDto({
    required this.period,
    this.date,
    this.startDate,
    this.endDate,
  });

  // Request laporan harian.
  factory FinancialReportQueryDto.daily({
    DateTime? date,
  }) {
    return FinancialReportQueryDto(
      period: ReportApiPeriod.daily,
      date: date,
    );
  }

  // Request laporan mingguan.
  factory FinancialReportQueryDto.weekly({
    DateTime? date,
  }) {
    return FinancialReportQueryDto(
      period: ReportApiPeriod.weekly,
      date: date,
    );
  }

  // Request laporan bulanan.
  factory FinancialReportQueryDto.monthly({
    DateTime? date,
  }) {
    return FinancialReportQueryDto(
      period: ReportApiPeriod.monthly,
      date: date,
    );
  }

  // Request laporan berdasarkan rentang tanggal.
  factory FinancialReportQueryDto.custom({
    required DateTime startDate,
    required DateTime endDate,
  }) {
    return FinancialReportQueryDto(
      period: ReportApiPeriod.custom,
      startDate: startDate,
      endDate: endDate,
    );
  }

  DateTime _calendarDate(DateTime value) {
    return DateTime.utc(
      value.year,
      value.month,
      value.day,
    );
  }

  // Membuat query sesuai kontrak backend.
  Map<String, dynamic> toQueryParameters() {
    final parameters = <String, dynamic>{
      'period': period.apiValue,
    };

    if (period == ReportApiPeriod.custom) {
      final start = startDate;
      final end = endDate;

      if (start == null || end == null) {
        throw ArgumentError(
          'Rentang tanggal wajib diisi.',
        );
      }

      final startDay = _calendarDate(start);
      final endDay = _calendarDate(end);

      if (startDay.isAfter(endDay)) {
        throw ArgumentError(
          'Tanggal awal tidak boleh melebihi tanggal akhir.',
        );
      }

      final totalDays =
          endDay.difference(startDay).inDays + 1;

      if (totalDays > 366) {
        throw ArgumentError(
          'Rentang laporan maksimal 366 hari.',
        );
      }

      parameters['start_date'] =
          JsonReader.formatDate(start);

      parameters['end_date'] =
          JsonReader.formatDate(end);

      return parameters;
    }

    if (startDate != null || endDate != null) {
      throw ArgumentError(
        'Gunakan periode custom untuk rentang tanggal.',
      );
    }

    if (date != null) {
      parameters['date'] =
          JsonReader.formatDate(date!);
    }

    return parameters;
  }
}