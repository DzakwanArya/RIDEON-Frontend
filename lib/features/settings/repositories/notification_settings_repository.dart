import 'package:dio/dio.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_response_parser.dart';

import '../dto/notification_settings_dto.dart';

/// Repository pengaturan notifikasi melalui REST API.
class NotificationSettingsRepository {
  final ApiClient _apiClient;

  NotificationSettingsRepository({required this._apiClient});

  // Mengambil pengaturan notifikasi pengguna.
  Future<NotificationSettingsDto> getSettings({
    CancelToken? cancelToken,
  }) async {
    final response = await _apiClient.get<dynamic>(
      ApiEndpoints.notificationSettings,
      cancelToken: cancelToken,
    );

    return ApiResponseParser.parseObject<NotificationSettingsDto>(
      response,
      fromJson: NotificationSettingsDto.fromJson,
    ).requireData();
  }

  // Menyimpan pengaturan notifikasi pengguna.
  Future<NotificationSettingsDto> updateSettings({
    required NotificationSettingsDto settings,
  }) async {
    if (settings.remindBeforeDays < 0 || settings.remindBeforeDays > 30) {
      throw ArgumentError('Interval pengingat harus 0–30 hari.');
    }

    final response = await _apiClient.put<dynamic>(
      ApiEndpoints.notificationSettings,
      data: settings.toJson(),
    );

    return ApiResponseParser.parseObject<NotificationSettingsDto>(
      response,
      fromJson: NotificationSettingsDto.fromJson,
    ).requireData();
  }
}
