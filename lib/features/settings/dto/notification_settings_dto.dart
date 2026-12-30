import '../../../core/utils/json_reader.dart';

/// Model pengaturan notifikasi pengguna.
class NotificationSettingsDto {
  final bool serviceReminderEnabled;
  final int remindBeforeDays;

  const NotificationSettingsDto({
    required this.serviceReminderEnabled,
    required this.remindBeforeDays,
  }) : assert(remindBeforeDays >= 0 && remindBeforeDays <= 30);

  // Membaca pengaturan dari backend.
  factory NotificationSettingsDto.fromJson(Map<String, dynamic> json) {
    final days = JsonReader.integer(json, 'remind_before_days');

    if (days < 0 || days > 30) {
      throw const FormatException('Interval pengingat tidak valid.');
    }

    return NotificationSettingsDto(
      serviceReminderEnabled: JsonReader.boolean(
        json,
        'service_reminder_enabled',
      ),
      remindBeforeDays: days,
    );
  }

  // Mengubah pengaturan menjadi JSON.
  Map<String, dynamic> toJson() {
    return {
      'service_reminder_enabled': serviceReminderEnabled,
      'remind_before_days': remindBeforeDays,
    };
  }

  // Membuat salinan pengaturan.
  NotificationSettingsDto copyWith({
    bool? serviceReminderEnabled,
    int? remindBeforeDays,
  }) {
    return NotificationSettingsDto(
      serviceReminderEnabled:
          serviceReminderEnabled ?? this.serviceReminderEnabled,
      remindBeforeDays: remindBeforeDays ?? this.remindBeforeDays,
    );
  }

  // Menentukan label interval pengingat.
  String get reminderLabel {
    if (remindBeforeDays == 0) {
      return 'Pada hari servis';
    }

    return '$remindBeforeDays hari sebelum servis';
  }
}
