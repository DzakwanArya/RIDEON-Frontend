import '../../../core/utils/json_reader.dart';

// Data pengguna dari backend
class UserDto {
  final int id;
  final String name;
  final String email;

  const UserDto({
    required this.id,
    required this.name,
    required this.email,
  });

  factory UserDto.fromJson(
    Map<String, dynamic> json,
  ) {
    return UserDto(
      id: JsonReader.id(json, 'id'),
      name: JsonReader.string(json, 'name'),
      email: JsonReader.string(json, 'email'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
    };
  }
}

// Request login
class LoginRequestDto {
  final String email;
  final String password;
  final String? deviceName;

  const LoginRequestDto({
    required this.email,
    required this.password,
    this.deviceName,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email.trim(),
      'password': password,
      if (deviceName != null)
        'device_name': deviceName,
    };
  }
}

// Request registrasi
class RegisterRequestDto {
  final String name;
  final String email;
  final String password;
  final String passwordConfirmation;
  final String? deviceName;

  const RegisterRequestDto({
    required this.name,
    required this.email,
    required this.password,
    required this.passwordConfirmation,
    this.deviceName,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name.trim(),
      'email': email.trim(),
      'password': password,
      'password_confirmation': passwordConfirmation,
      if (deviceName != null)
        'device_name': deviceName,
    };
  }
}

// Response login dan register
class AuthResponseDto {
  final UserDto user;
  final String token;
  final String tokenType;
  final DateTime? expiresAt;

  const AuthResponseDto({
    required this.user,
    required this.token,
    required this.tokenType,
    required this.expiresAt,
  });

  factory AuthResponseDto.fromJson(
    Map<String, dynamic> json,
  ) {
    final token = JsonReader.string(json, 'token');
    final tokenType = JsonReader.string(json, 'token_type');

    if (token.trim().isEmpty ||
        tokenType.toLowerCase() != 'bearer') {
      throw const FormatException(
        'Response autentikasi tidak valid.',
      );
    }

    return AuthResponseDto(
      user: UserDto.fromJson(
        JsonReader.object(json, 'user'),
      ),
      token: token,
      tokenType: tokenType,
      expiresAt: JsonReader.nullableTimestamp(
        json,
        'expires_at',
      ),
    );
  }

  // Memeriksa masa berlaku token
  bool get isExpired {
    final expiration = expiresAt;

    return expiration != null &&
        !expiration.isAfter(DateTime.now().toUtc());
  }
}
