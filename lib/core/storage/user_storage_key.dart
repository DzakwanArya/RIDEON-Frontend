import '../config/api_config.dart';

/// Menghasilkan storage key berdasarkan identitas pengguna.
class UserStorageKey {
  UserStorageKey._();

  static String forUser(String resource, int? userId) {
    // Memisahkan penyimpanan demo dari akun backend.
    if (userId == null) {
      return 'rideon_demo_v2_$resource';
    }

    // Memvalidasi ID pengguna.
    if (userId <= 0) {
      throw ArgumentError.value(
        userId,
        'userId',
        'User ID harus berupa integer positif.',
      );
    }

    // Memisahkan data antar environment backend.
    final environment = Uri.encodeComponent(ApiConfig.baseUrl);

    return 'rideon_v2_${environment}_user_${userId}_$resource';
  }
}
