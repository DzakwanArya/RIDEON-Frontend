import 'package:shared_preferences/shared_preferences.dart';

class OnboardingService {
  static const String _key = 'onboarding_completed';

  // Memeriksa apakah pengguna sudah menyelesaikan onboarding.
  static Future<bool> isCompleted() async {
    final preferences = await SharedPreferences.getInstance();

    return preferences.getBool(_key) ?? false;
  }

  // Menyimpan status onboarding pengguna.
  static Future<void> complete() async {
    final preferences = await SharedPreferences.getInstance();

    final saved = await preferences.setBool(_key, true);

    if (!saved) {
      throw StateError('Gagal menyimpan status onboarding.');
    }
  }

  // Mengatur ulang status onboarding.
  static Future<void> reset() async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.remove(_key);
  }
}