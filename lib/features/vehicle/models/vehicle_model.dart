enum ServiceStatus {
  safe,
  upcoming,
  dueToday,
  overdue,
}

class VehicleModel {
  final String id;
  final String name;
  final String brand;
  final String plateNumber;
  final int year;
  final bool isPrimary;
  final DateTime lastServiceDate;
  final int serviceIntervalMonths;
  final List<DateTime> serviceHistory;

  const VehicleModel({
    required this.id,
    required this.name,
    required this.brand,
    required this.plateNumber,
    required this.year,
    required this.lastServiceDate,
    this.isPrimary = false,
    this.serviceIntervalMonths = 3,
    this.serviceHistory = const [],
  });

  // Menghitung tanggal service berikutnya.
  DateTime get nextServiceDate {
    final target = DateTime(
      lastServiceDate.year,
      lastServiceDate.month + serviceIntervalMonths,
    );

    final lastDay = DateTime(
      target.year,
      target.month + 1,
      0,
    ).day;

    final day = lastServiceDate.day > lastDay
        ? lastDay
        : lastServiceDate.day;

    return DateTime(target.year, target.month, day);
  }

  // Menghitung sisa hari menuju service.
  int get daysRemaining {
    final now = DateTime.now();
    final next = nextServiceDate;

    return DateTime.utc(
      next.year,
      next.month,
      next.day,
    ).difference(
      DateTime.utc(now.year, now.month, now.day),
    ).inDays;
  }

  ServiceStatus get serviceStatus {
    if (daysRemaining < 0) return ServiceStatus.overdue;
    if (daysRemaining == 0) return ServiceStatus.dueToday;
    if (daysRemaining <= 7) return ServiceStatus.upcoming;

    return ServiceStatus.safe;
  }

  String get statusLabel {
    switch (serviceStatus) {
      case ServiceStatus.safe:
        return 'Jadwal service aman';
      case ServiceStatus.upcoming:
        return 'Segera service';
      case ServiceStatus.dueToday:
        return 'Service hari ini';
      case ServiceStatus.overdue:
        return 'Terlambat service';
    }
  }

  String get countdownLabel {
    if (daysRemaining < 0) {
      return '${daysRemaining.abs()} hari terlambat';
    }

    if (daysRemaining == 0) return 'Hari ini';

    return '$daysRemaining hari lagi';
  }

  // Menghitung progres jadwal perawatan.
  double get serviceProgress {
    final start = DateTime.utc(
      lastServiceDate.year,
      lastServiceDate.month,
      lastServiceDate.day,
    );

    final next = nextServiceDate;

    final totalDays = DateTime.utc(
      next.year,
      next.month,
      next.day,
    ).difference(start).inDays;

    if (totalDays <= 0) return 1;

    return ((totalDays - daysRemaining) / totalDays)
        .clamp(0.0, 1.0)
        .toDouble();
  }

  // Membuat salinan data kendaraan.
  VehicleModel copyWith({
    String? name,
    String? brand,
    String? plateNumber,
    int? year,
    bool? isPrimary,
    DateTime? lastServiceDate,
    int? serviceIntervalMonths,
    List<DateTime>? serviceHistory,
  }) {
    return VehicleModel(
      id: id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      plateNumber: plateNumber ?? this.plateNumber,
      year: year ?? this.year,
      isPrimary: isPrimary ?? this.isPrimary,
      lastServiceDate:
          lastServiceDate ?? this.lastServiceDate,
      serviceIntervalMonths:
          serviceIntervalMonths ?? this.serviceIntervalMonths,
      serviceHistory:
          serviceHistory ?? this.serviceHistory,
    );
  }

  // Mengubah JSON menjadi model kendaraan.
  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    return VehicleModel(
      id: json['id'] as String,
      name: json['name'] as String,
      brand: json['brand'] as String,
      plateNumber: json['plate_number'] as String,
      year: (json['year'] as num).toInt(),
      isPrimary: json['is_primary'] as bool? ?? false,
      lastServiceDate: DateTime.parse(
        json['last_service_date'] as String,
      ),
      serviceIntervalMonths:
          (json['service_interval_months'] as num).toInt(),
      serviceHistory: List.unmodifiable(
        (json['service_history'] as List<dynamic>? ?? [])
            .map((item) => DateTime.parse(item as String)),
      ),
    );
  }

  // Mengubah model menjadi JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'brand': brand,
      'plate_number': plateNumber,
      'year': year,
      'is_primary': isPrimary,
      'last_service_date':
          lastServiceDate.toIso8601String(),
      'service_interval_months': serviceIntervalMonths,
      'service_history': serviceHistory
          .map((date) => date.toIso8601String())
          .toList(),
    };
  }
}