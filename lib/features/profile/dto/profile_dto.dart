import '../../auth/dto/auth_dto.dart';

// Model profil menggunakan struktur user backend
typedef ProfileDto = UserDto;

// Request memperbarui profil
class UpdateProfileRequestDto {
  final String name;

  const UpdateProfileRequestDto({required this.name});

  Map<String, dynamic> toJson() {
    return {'name': name.trim()};
  }
}

// Request mengganti password
class ChangePasswordRequestDto {
  final String currentPassword;
  final String password;
  final String passwordConfirmation;

  const ChangePasswordRequestDto({
    required this.currentPassword,
    required this.password,
    required this.passwordConfirmation,
  });

  Map<String, dynamic> toJson() {
    return {
      'current_password': currentPassword,
      'password': password,
      'password_confirmation': passwordConfirmation,
    };
  }
}
