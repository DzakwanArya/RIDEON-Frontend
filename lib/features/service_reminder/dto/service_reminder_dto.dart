import '../../../core/utils/json_reader.dart';

// Data jadwal servis dari backend
class ServiceReminderDto {
  final int id;
  final int vehicleId;
  final String serviceType;
  final DateTime lastServiceDate;
  final int intervalMonths;
  final String? notes;
  final DateTime nextServiceDate;
  final int daysRemaining;
  final String status;

  const ServiceReminderDto({
    required this.id,
    required this.vehicleId,
    required this.serviceType,
    required this.lastServiceDate,
    required this.intervalMonths,
    required this.nextServiceDate,
    required this.daysRemaining,
    required this.status,
    this.notes,
  });

  factory ServiceReminderDto.fromJson(
    Map<String, dynamic> json,
  ) {
    return ServiceReminderDto(
      id: JsonReader.id(json, 'id'),
      vehicleId: JsonReader.id(json, 'vehicle_id'),
      serviceType: JsonReader.string(
        json,
        'service_type',
      ),
      lastServiceDate: JsonReader.date(
        json,
        'last_service_date',
      ),
      intervalMonths: JsonReader.integer(
        json,
        'interval_months',
      ),
      notes: JsonReader.nullableString(json, 'notes'),
      nextServiceDate: JsonReader.date(
        json,
        'next_service_date',
      ),
      daysRemaining: JsonReader.integer(
        json,
        'days_remaining',
      ),
      status: JsonReader.string(json, 'status'),
    );
  }

  // Status jadwal servis
  bool get isOverdue => status == 'overdue';

  bool get isDueToday => status == 'due_today';

  bool get isDueSoon => status == 'due_soon';

  bool get isUpcoming => status == 'upcoming';

  // Label status untuk tampilan
  String get statusLabel {
    switch (status) {
      case 'overdue':
        return 'Terlambat';

      case 'due_today':
        return 'Servis Hari Ini';

      case 'due_soon':
        return 'Segera Servis';

      case 'upcoming':
        return 'Aman';

      default:
        return 'Status Tidak Diketahui';
    }
  }

  // Label hitung mundur servis
  String get countdownLabel {
    if (daysRemaining < 0) {
      return '${daysRemaining.abs()} hari terlambat';
    }

    if (daysRemaining == 0) {
      return 'Hari ini';
    }

    return '$daysRemaining hari lagi';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'service_type': serviceType,
      'last_service_date':
          JsonReader.formatDate(lastServiceDate),
      'interval_months': intervalMonths,
      'notes': notes,
      'next_service_date':
          JsonReader.formatDate(nextServiceDate),
      'days_remaining': daysRemaining,
      'status': status,
    };
  }
}

// Request tambah dan edit jadwal servis
class ServiceReminderRequestDto {
  final int vehicleId;
  final String serviceType;
  final DateTime lastServiceDate;
  final int intervalMonths;
  final String? notes;

  const ServiceReminderRequestDto({
    required this.vehicleId,
    required this.serviceType,
    required this.lastServiceDate,
    required this.intervalMonths,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'vehicle_id': vehicleId,
      'service_type': serviceType.trim(),
      'last_service_date':
          JsonReader.formatDate(lastServiceDate),
      'interval_months': intervalMonths,
      'notes': notes,
    };
  }
}

// Request menyelesaikan servis
class CompleteServiceRequestDto {
  final DateTime serviceDate;
  final String? notes;

  const CompleteServiceRequestDto({
    required this.serviceDate,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'service_date': JsonReader.formatDate(serviceDate),
      'notes': notes,
    };
  }
}
