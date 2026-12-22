import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static const String _tokenKey = 'access_token';

  // Menyimpan token autentikasi
  Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  // Mengambil token autentikasi
  Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  // Memeriksa ketersediaan token
  Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // Menghapus token saat logout
  Future<void> deleteToken() async {
    await _storage.delete(key: _tokenKey);
  }
}
