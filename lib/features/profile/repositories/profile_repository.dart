import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/storage/user_storage_key.dart';

import '../models/profile_model.dart';

class ProfileRepository {
  final String _storageKey;

  ProfileRepository({int? userId})
    : _storageKey = UserStorageKey.forUser('profile', userId);

  // Mengambil profil lokal pengguna aktif.
  Future<ProfileModel> getProfile() async {
    final preferences = await SharedPreferences.getInstance();

    final rawData = preferences.getString(_storageKey);

    if (rawData == null || rawData.isEmpty) {
      return ProfileModel.empty;
    }

    return ProfileModel.fromJson(
      Map<String, dynamic>.from(jsonDecode(rawData) as Map),
    );
  }

  // Menyimpan perubahan profil pengguna aktif.
  Future<void> saveProfile(ProfileModel profile) async {
    final preferences = await SharedPreferences.getInstance();

    final success = await preferences.setString(
      _storageKey,
      jsonEncode(profile.toJson()),
    );

    if (!success) {
      throw StateError('Gagal menyimpan profil.');
    }
  }
}
