import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_spacing.dart';

/// Komponen input reusable aplikasi RIDEON.
class AppTextField extends StatefulWidget {
  final String? label;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final String? prefixText;
  final String? suffixText;

  final TextEditingController? controller;
  final FocusNode? focusNode;

  final IconData? prefixIcon;
  final Widget? suffixIcon;

  final TextInputType keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;

  final bool isPassword;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final bool autocorrect;

  final int maxLines;
  final int? maxLength;

  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final VoidCallback? onTap;

  final AutovalidateMode autovalidateMode;

  const AppTextField({
    super.key,
    this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.prefixText,
    this.suffixText,
    this.controller,
    this.focusNode,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType = TextInputType.text,
    this.textInputAction,
    this.inputFormatters,
    this.autofillHints,
    this.isPassword = false,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.autocorrect = true,
    this.maxLines = 1,
    this.maxLength,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.onTap,
    this.autovalidateMode = AutovalidateMode.disabled,
  }) : assert(maxLines > 0);

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  // Menyimpan status visibilitas password
  bool _obscureText = true;

  // Mengembalikan visibilitas saat jenis input berubah
  @override
  void didUpdateWidget(covariant AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.isPassword != widget.isPassword) {
      _obscureText = true;
    }
  }

  // Mengubah visibilitas password
  void _togglePasswordVisibility() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }

  // Membuat ikon tambahan pada sisi kanan input
  Widget? _buildSuffixIcon() {
    if (widget.isPassword) {
      return IconButton(
        onPressed: widget.enabled ? _togglePasswordVisibility : null,
        tooltip: _obscureText ? 'Tampilkan password' : 'Sembunyikan password',
        icon: Icon(
          _obscureText
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
        ),
      );
    }

    return widget.suffixIcon;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Mempertahankan label visual tanpa duplikasi semantics
        if (widget.label != null) ...[
          ExcludeSemantics(
            child: Text(
              widget.label!,
              style: theme.textTheme.titleSmall?.copyWith(
                color: widget.enabled
                    ? theme.colorScheme.onSurface
                    : theme.disabledColor,
              ),
            ),
          ),
          AppSpacing.verticalSM,
        ],

        // Menghubungkan label dengan semantic input
        Semantics(
          label: widget.label,
          child: TextFormField(
            controller: widget.controller,
            focusNode: widget.focusNode,
            keyboardType: widget.isPassword
                ? TextInputType.visiblePassword
                : widget.keyboardType,
            textInputAction: widget.textInputAction,
            inputFormatters: widget.inputFormatters,
            autofillHints: widget.autofillHints,

            // Konfigurasi status input
            enabled: widget.enabled,
            readOnly: widget.readOnly,
            autofocus: widget.autofocus,
            obscureText: widget.isPassword && _obscureText,
            autocorrect: !widget.isPassword && widget.autocorrect,
            enableSuggestions: !widget.isPassword,

            // Konfigurasi panjang input
            maxLines: widget.isPassword ? 1 : widget.maxLines,
            maxLength: widget.maxLength,

            // Menghubungkan error eksternal dengan state validasi form
            forceErrorText: widget.errorText,

            // Konfigurasi validasi dan interaksi
            validator: widget.validator,
            autovalidateMode: widget.autovalidateMode,
            onChanged: widget.onChanged,
            onFieldSubmitted: widget.onFieldSubmitted,
            onTap: widget.onTap,

            style: theme.textTheme.bodyMedium?.copyWith(
              color: widget.enabled
                  ? theme.colorScheme.onSurface
                  : theme.disabledColor,
            ),

            // Dekorasi tambahan tanpa mengubah tema global
            decoration: InputDecoration(
              hintText: widget.hint,
              helperText: widget.helperText,

              // Mendukung pesan validasi pada ukuran teks besar
              errorMaxLines: 5,

              prefixText: widget.prefixText,
              suffixText: widget.suffixText,
              prefixIcon: widget.prefixIcon != null
                  ? Icon(widget.prefixIcon)
                  : null,
              suffixIcon: _buildSuffixIcon(),
              alignLabelWithHint: widget.maxLines > 1,
            ),
          ),
        ),
      ],
    );
  }
}
