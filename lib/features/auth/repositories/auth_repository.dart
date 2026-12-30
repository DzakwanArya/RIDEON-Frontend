import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/api_response_parser.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../dto/auth_dto.dart';

class AuthRepository {
  final ApiClient _apiClient;
  final SecureStorageService _storage;

  AuthRepository({required this._apiClient, required this._storage});

  // Login menggunakan Laravel Sanctum
  Future<UserDto> login({
    required String email,
    required String password,
  }) async {
    final request = LoginRequestDto(
      email: email,
      password: password,
      deviceName: 'RIDEON Mobile',
    );

    final response = await _apiClient.post<dynamic>(
      ApiEndpoints.login,
      data: request.toJson(),
    );

    final result = ApiResponseParser.parseObject<AuthResponseDto>(
      response,
      fromJson: AuthResponseDto.fromJson,
    );

    final session = result.data;

    if (session == null) {
      throw ApiException.invalidResponse();
    }

    await _saveSession(session);

    return session.user;
  }

  // Mendaftarkan akun pengguna baru
  Future<UserDto> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final request = RegisterRequestDto(
      name: name,
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
      deviceName: 'RIDEON Mobile',
    );

    final response = await _apiClient.post<dynamic>(
      ApiEndpoints.register,
      data: request.toJson(),
    );

    final result = ApiResponseParser.parseObject<AuthResponseDto>(
      response,
      fromJson: AuthResponseDto.fromJson,
    );

    final session = result.data;

    if (session == null) {
      throw ApiException.invalidResponse();
    }

    await _saveSession(session);

    return session.user;
  }

  // Menyimpan token dan waktu kedaluwarsa
  Future<void> _saveSession(AuthResponseDto session) async {
    if (session.isExpired) {
      throw const ApiException(
        message: 'Token autentikasi telah kedaluwarsa.',
        statusCode: 401,
        type: ApiErrorType.unauthorized,
      );
    }

    try {
      await _storage.saveToken(session.token);

      await _storage.saveTokenExpiration(session.expiresAt);
    } catch (_) {
      await _storage.deleteToken();

      throw const ApiException(
        message: 'Gagal menyimpan sesi autentikasi.',
        type: ApiErrorType.security,
      );
    }
  }

  // Mengambil informasi pengguna aktif
  Future<UserDto> getCurrentUser() async {
    final response = await _apiClient.get<dynamic>(ApiEndpoints.profile);

    final result = ApiResponseParser.parseObject<UserDto>(
      response,
      fromJson: UserDto.fromJson,
    );

    final user = result.data;

    if (user == null) {
      throw ApiException.invalidResponse();
    }

    return user;
  }

  // Memulihkan sesi pengguna yang tersimpan
  Future<UserDto?> restoreSession() async {
    final hasToken = await _storage.hasToken();

    if (!hasToken) {
      return null;
    }

    if (await _storage.isTokenExpired()) {
      await clearSession();
      return null;
    }

    try {
      return await getCurrentUser();
    } on ApiException catch (error) {
      if (error.isUnauthorized) {
        await clearSession();
        return null;
      }

      rethrow;
    }
  }

  // Mencabut token aktif melalui backend
  Future<void> logout() async {
    if (!await _storage.hasToken()) {
      await clearSession();
      return;
    }

    try {
      final response = await _apiClient.post<dynamic>(ApiEndpoints.logout);

      ApiResponseParser.parseEmpty(response);
    } on ApiException catch (error) {
      if (!error.isUnauthorized) {
        rethrow;
      }
    }

    await clearSession();
  }

  // Menghapus sesi dari secure storage
  Future<void> clearSession() async {
    await _storage.deleteToken();
  }
}
