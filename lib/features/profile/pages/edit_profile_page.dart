import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../auth/utils/auth_validators.dart';
import '../providers/profile_provider.dart';

class EditProfilePage extends StatefulWidget {
  final ProfileProvider provider;

  const EditProfilePage({
    super.key,
    required this.provider,
  });

  @override
  State<EditProfilePage> createState() =>
      _EditProfilePageState();
}

class _EditProfilePageState
    extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    // Mengisi data profil sebelumnya.
    final profile = widget.provider.profile;

    _nameController.text = profile.name;
    _emailController.text = profile.email;
    _phoneController.text = profile.phone;
  }

  String? _validateName(String? value) {
    final name = value?.trim() ?? '';

    if (name.length < 3) {
      return 'Nama minimal 3 karakter.';
    }

    if (name.length > 100) {
      return 'Nama maksimal 100 karakter.';
    }

    return null;
  }

  String? _validatePhone(String? value) {
    final phone = value?.trim() ?? '';

    if (phone.isEmpty) return null;

    if (!RegExp(r'^\+?[0-9]{8,15}$')
        .hasMatch(phone)) {
      return 'Nomor telepon tidak valid.';
    }

    return null;
  }

  // Menyimpan perubahan profil.
  Future<void> _saveProfile() async {
    if (_isSaving) return;

    FocusScope.of(context).unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _isSaving = true);

    final updated = widget.provider.profile.copyWith(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
    );

    final success =
        await widget.provider.updateProfile(updated);

    if (!mounted) return;

    setState(() => _isSaving = false);

    if (success) {
      Navigator.of(context).pop(true);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.provider.error ??
              'Gagal memperbarui profil.',
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopScope(
      canPop: !_isSaving,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Edit Profil'),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 600,
              ),
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Center(
                      child: CircleAvatar(
                        radius: 48,
                        backgroundColor:
                            const Color(0xFFBBF7D0),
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
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Perbarui informasi profil RIDEON kamu.',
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
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),

                    // Input alamat email.
                    AppTextField(
                      label: 'Email',
                      hint: 'nama@email.com',
                      controller: _emailController,
                      prefixIcon: Icons.email_outlined,
                      keyboardType:
                          TextInputType.emailAddress,
                      validator: AuthValidators.email,
                      enabled: !_isSaving,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),

                    // Input nomor telepon.
                    AppTextField(
                      label: 'Nomor telepon',
                      hint: '081234567890',
                      controller: _phoneController,
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'[0-9+]'),
                        ),
                        LengthLimitingTextInputFormatter(16),
                      ],
                      validator: _validatePhone,
                      enabled: !_isSaving,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _saveProfile(),
                    ),
                    const SizedBox(height: 24),

                    // Informasi penyimpanan lokal.
                    const AppCard(
                      child: Row(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.info_outline_rounded),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Informasi profil disimpan '
                              'sementara pada perangkat ini.',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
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