class ProfileModel {
  final String name;
  final String email;
  final String phone;

  const ProfileModel({
    required this.name,
    required this.email,
    this.phone = '',
  });

  // Profil sementara sebelum integrasi backend.
  static const empty = ProfileModel(
    name: 'Driver RIDEON',
    email: '',
  );

  // Membuat inisial untuk avatar.
  String get initials {
    final words = name.trim().split(RegExp(r'\s+'));

    if (name.trim().isEmpty) return 'R';

    if (words.length == 1) {
      return words.first[0].toUpperCase();
    }

    return '${words.first[0]}${words.last[0]}'
        .toUpperCase();
  }

  String get firstName {
    if (name.trim().isEmpty) return 'Sobat RIDEON';

    return name.trim().split(RegExp(r'\s+')).first;
  }

  // Memperbarui informasi profil.
  ProfileModel copyWith({
    String? name,
    String? email,
    String? phone,
  }) {
    return ProfileModel(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
    );
  }

  factory ProfileModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return ProfileModel(
      name: json['name'] as String? ?? 'Driver RIDEON',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
    };
  }
}