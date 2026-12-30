import '../../../core/utils/json_reader.dart';
import '../../../core/utils/money.dart';

import '../../reports/dto/financial_report_dto.dart';
import '../../service_reminder/dto/service_reminder_dto.dart';

/// Data aktivitas transaksi terbaru.
class RecentTransactionDto {
  final int id;
  final String type;
  final DateTime date;
  final Money amount;
  final String? description;

  const RecentTransactionDto({
    required this.id,
    required this.type,
    required this.date,
    required this.amount,
    this.description,
  });

  // Membaca transaksi dari backend.
  factory RecentTransactionDto.fromJson(
    Map<String, dynamic> json,
  ) {
    final type = JsonReader.string(
      json,
      'type',
    );

    if (type != 'income' && type != 'expense') {
      throw const FormatException(
        'Jenis transaksi tidak valid.',
      );
    }

    return RecentTransactionDto(
      id: JsonReader.id(json, 'id'),
      type: type,
      date: JsonReader.date(json, 'date'),
      amount: Money.fromJson(json['amount']),
      description: JsonReader.nullableString(
        json,
        'description',
      ),
    );
  }

  bool get isIncome => type == 'income';

  bool get isExpense => type == 'expense';

  // Identitas transaksi berdasarkan jenis dan ID.
  String get uniqueKey => '$type-$id';

  String get typeLabel {
    return isIncome
        ? 'Pendapatan'
        : 'Pengeluaran';
  }

  // Judul aktivitas yang ditampilkan pada Dashboard.
  String get displayTitle {
    final notes = description?.trim() ?? '';

    return notes.isEmpty
        ? typeLabel
        : notes;
  }
}

/// Ringkasan Dashboard dari backend.
class DashboardDto {
  final DateTime startDate;
  final DateTime endDate;

  final Money totalOrderIncome;
  final Money totalTip;
  final Money totalIncome;
  final Money totalExpense;
  final Money netIncome;

  final List<FinancialSeriesDto> weeklySeries;

  final List<RecentTransactionDto> recentTransactions;

  final ServiceReminderDto? nextService;

  DashboardDto({
    required this.startDate,
    required this.endDate,
    required this.totalOrderIncome,
    required this.totalTip,
    required this.totalIncome,
    required this.totalExpense,
    required this.netIncome,
    required List<FinancialSeriesDto> weeklySeries,
    required List<RecentTransactionDto> recentTransactions,
    this.nextService,
  }) : weeklySeries = List.unmodifiable(weeklySeries),
       recentTransactions = List.unmodifiable(
         recentTransactions,
       );

  // Membaca informasi Dashboard.
  factory DashboardDto.fromJson(
    Map<String, dynamic> json,
  ) {
    if (!json.containsKey('next_service')) {
      throw const FormatException(
        'Data next_service tidak tersedia.',
      );
    }

    final rawNextService = json['next_service'];

    if (rawNextService != null &&
        rawNextService is! Map<String, dynamic>) {
      throw const FormatException(
        'Format next_service tidak valid.',
      );
    }

    return DashboardDto(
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
      weeklySeries: JsonReader.list(
        json,
        'weekly_series',
        FinancialSeriesDto.fromJson,
      ),
      recentTransactions: JsonReader.list(
        json,
        'recent_transactions',
        RecentTransactionDto.fromJson,
      ),
      nextService: rawNextService == null
          ? null
          : ServiceReminderDto.fromJson(
              rawNextService as Map<String, dynamic>,
            ),
    );
  }

  // Kondisi keuangan pengguna.
  bool get isProfit => netIncome.isPositive;

  bool get isLoss => netIncome.isNegative;

  bool get isBreakEven => netIncome.isZero;

  bool get hasRecentTransactions =>
      recentTransactions.isNotEmpty;

  bool get hasNextService =>
      nextService != null;

  // Persentase pendapatan bersih terhadap pemasukan.
  double get profitMargin {
    if (totalIncome.isZero) return 0;

    return netIncome.minorUnits /
        totalIncome.minorUnits *
        100;
  }
}

/// Parameter filter Dashboard.
class DashboardQueryDto {
  final DateTime? startDate;
  final DateTime? endDate;

  const DashboardQueryDto({
    this.startDate,
    this.endDate,
  });

  // Membuat rentang tanggal hari ini berdasarkan WIB.
  factory DashboardQueryDto.today() {
    final now = DateTime.now()
        .toUtc()
        .add(const Duration(hours: 7));

    final today = DateTime(
      now.year,
      now.month,
      now.day,
    );

    return DashboardQueryDto(
      startDate: today,
      endDate: today,
    );
  }

  // Mengubah tanggal menjadi tanggal kalender.
  DateTime _calendarDate(DateTime date) {
    return DateTime.utc(
      date.year,
      date.month,
      date.day,
    );
  }

  // Membuat query parameter Dashboard.
  Map<String, dynamic> toQueryParameters() {
    if ((startDate == null) !=
        (endDate == null)) {
      throw ArgumentError(
        'Tanggal awal dan akhir harus diisi bersamaan.',
      );
    }

    final start = startDate;
    final end = endDate;

    // Backend menggunakan hari ini jika filter kosong.
    if (start == null || end == null) {
      return {};
    }

    final startDay = _calendarDate(start);
    final endDay = _calendarDate(end);

    if (startDay.isAfter(endDay)) {
      throw ArgumentError(
        'Rentang tanggal tidak valid.',
      );
    }

    final totalDays =
        endDay.difference(startDay).inDays + 1;

    if (totalDays > 366) {
      throw ArgumentError(
        'Rentang Dashboard maksimal 366 hari.',
      );
    }

    return {
      'start_date': JsonReader.formatDate(start),
      'end_date': JsonReader.formatDate(end),
    };
  }
}