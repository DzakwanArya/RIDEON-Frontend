import 'package:flutter/material.dart';

import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../providers/profile_provider.dart';

class EditProfilePage extends StatefulWidget {
  final ProfileProvider provider;

  const EditProfilePage({super.key, required this.provider});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    // Mengisi data profil dari backend.
    final profile = widget.provider.profile;

    _nameController.text = profile.name;
    _emailController.text = profile.email;
  }

  // Memvalidasi nama pengguna.
  String? _validateName(String? value) {
    final name = value?.trim() ?? '';

    if (name.isEmpty) {
      return 'Nama wajib diisi.';
    }

    if (name.runes.length > 100) {
      return 'Nama maksimal 100 karakter.';
    }

    return null;
  }

  // Menyimpan perubahan profil.
  Future<void> _saveProfile() async {
    if (_isSaving || !widget.provider.canEdit) {
      return;
    }

    FocusScope.of(context).unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _isSaving = true);

    final updated = widget.provider.profile.copyWith(
      name: _nameController.text.trim(),
    );

    final success = await widget.provider.updateProfile(updated);

    if (!mounted) return;

    setState(() => _isSaving = false);

    if (success) {
      Navigator.of(context).pop(true);
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(widget.provider.error ?? 'Gagal memperbarui profil.'),
        ),
      );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopScope(
      canPop: !_isSaving,
      child: Scaffold(
        appBar: AppBar(title: const Text('Edit Profil')),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Avatar pengguna.
                    Center(
                      child: CircleAvatar(
                        radius: 48,
                        backgroundColor: const Color(0xFFBBF7D0),
                        child: Text(
                          widget.provider.profile.initials,
                          style: const TextStyle(
                            color: Color(0xFF14532D),
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    Text(
                      'Informasi pribadi',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Perbarui informasi akun RIDEON kamu.',
                      style: theme.textTheme.bodyMedium,
                    ),

                    const SizedBox(height: 24),

                    // Input nama lengkap.
                    AppTextField(
                      label: 'Nama lengkap',
                      hint: 'Masukkan nama kamu',
                      controller: _nameController,
                      prefixIcon: Icons.person_outline,
                      validator: _validateName,
                      maxLength: 100,
                      enabled: !_isSaving,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _saveProfile(),
                    ),

                    const SizedBox(height: 16),

                    // Email hanya dapat dilihat.
                    AppTextField(
                      label: 'Email',
                      hint: 'Alamat email akun',
                      controller: _emailController,
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      enabled: false,
                    ),

                    const SizedBox(height: 24),

                    // Informasi perubahan profil.
                    const AppCard(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.cloud_done_outlined),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Perubahan nama akan disimpan '
                              'ke server RIDEON. Alamat email '
                              'belum dapat diubah.',
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Tombol menyimpan perubahan.
                    AppButton(
                      label: 'Simpan Perubahan',
                      icon: Icons.save_outlined,
                      isLoading: _isSaving,
                      loadingLabel: 'Menyimpan...',
                      onPressed: _saveProfile,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
