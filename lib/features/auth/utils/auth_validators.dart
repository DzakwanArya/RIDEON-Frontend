class AuthValidators {
  AuthValidators._();

  // Validasi nama lengkap.
  static String? name(String? value) {
    final name = value?.trim() ?? '';

    if (name.isEmpty) {
      return 'Nama lengkap wajib diisi.';
    }

    if (name.length < 3) {
      return 'Nama minimal 3 karakter.';
    }

    if (name.length > 100) {
      return 'Nama maksimal 100 karakter.';
    }

    return null;
  }

  // Validasi alamat email.
  static String? email(String? value) {
    final email = value?.trim() ?? '';

    if (email.isEmpty) {
      return 'Email wajib diisi.';
    }

    final pattern = RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    );

    if (!pattern.hasMatch(email)) {
      return 'Format email tidak valid.';
    }

    return null;
  }

  // Validasi password login.
  static String? loginPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password wajib diisi.';
    }

    return null;
  }

  // Validasi password pendaftaran.
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password wajib diisi.';
    }

    if (value.length < 8) {
      return 'Password minimal 8 karakter.';
    }

    return null;
  }

  // Memastikan kedua password sama.
  static String? confirmPassword(
    String? value,
    String password,
  ) {
    if (value == null || value.isEmpty) {
      return 'Konfirmasi password wajib diisi.';
    }

    if (value != password) {
      return 'Password tidak cocok.';
    }

    return null;
  }
}