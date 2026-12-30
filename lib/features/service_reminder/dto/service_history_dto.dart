import '../../../core/utils/json_reader.dart';

class ServiceHistoryDto {
  final int id;
  final int serviceReminderId;
  final int vehicleId;
  final DateTime serviceDate;
  final String? notes;

  const ServiceHistoryDto({
    required this.id,
    required this.serviceReminderId,
    required this.vehicleId,
    required this.serviceDate,
    this.notes,
  });

  // Membaca riwayat servis
  factory ServiceHistoryDto.fromJson(
    Map<String, dynamic> json,
  ) {
    return ServiceHistoryDto(
      id: JsonReader.id(json, 'id'),
      serviceReminderId: JsonReader.id(
        json,
        'service_reminder_id',
      ),
      vehicleId: JsonReader.id(json, 'vehicle_id'),
      serviceDate: JsonReader.date(json, 'service_date'),
      notes: JsonReader.nullableString(json, 'notes'),
    );
  }
}
