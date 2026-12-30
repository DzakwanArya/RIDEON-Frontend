import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_response_parser.dart';
import '../dto/profile_dto.dart';

class ProfileApiRepository {
  final ApiClient _apiClient;

  ProfileApiRepository({required this._apiClient});

  // Mengambil profil pengguna aktif.
  Future<ProfileDto> getProfile({CancelToken? cancelToken}) async {
    final response = await _apiClient.get<dynamic>(
      ApiEndpoints.profile,
      cancelToken: cancelToken,
    );

    return ApiResponseParser.parseObject<ProfileDto>(
      response,
      fromJson: ProfileDto.fromJson,
    ).requireData();
  }

  // Memperbarui nama pengguna.
  Future<ProfileDto> updateProfile({required String name}) async {
    final normalizedName = name.trim();

    if (normalizedName.isEmpty || normalizedName.runes.length > 100) {
      throw ArgumentError('Nama harus terdiri dari 1–100 karakter.');
    }

    final request = UpdateProfileRequestDto(name: normalizedName);

    final response = await _apiClient.patch<dynamic>(
      ApiEndpoints.profile,
      data: request.toJson(),
    );

    return ApiResponseParser.parseObject<ProfileDto>(
      response,
      fromJson: ProfileDto.fromJson,
    ).requireData();
  }

  // Mengubah password akun pengguna.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String passwordConfirmation,
  }) async {
    if (currentPassword.isEmpty || utf8.encode(currentPassword).length > 72) {
      throw ArgumentError('Password saat ini tidak valid.');
    }

    if (newPassword.runes.length < 8 || utf8.encode(newPassword).length > 72) {
      throw ArgumentError(
        'Password baru minimal 8 karakter '
        'dan maksimal 72 byte.',
      );
    }

    if (newPassword != passwordConfirmation) {
      throw ArgumentError('Konfirmasi password tidak sesuai.');
    }

    final request = ChangePasswordRequestDto(
      currentPassword: currentPassword,
      password: newPassword,
      passwordConfirmation: passwordConfirmation,
    );

    final response = await _apiClient.put<dynamic>(
      ApiEndpoints.changePassword,
      data: request.toJson(),
    );

    ApiResponseParser.parseEmpty(response);
  }
}
