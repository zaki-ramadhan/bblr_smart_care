import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';

enum AppTextFieldType { text, email, phone, password }

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.labelText,
    this.hintText,
    this.prefixIcon,
    this.keyboardType,
    this.inputFormatters,
    this.errorText,
    this.type = AppTextFieldType.text,
  });

  final TextEditingController controller;
  final String labelText;
  final String? hintText;
  final Widget? prefixIcon;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? errorText;
  final AppTextFieldType type;

  String? validate() {
    final value = controller.text.trim();
    return switch (type) {
      AppTextFieldType.email => validateEmail(value),
      AppTextFieldType.phone => validatePhone(value),
      _ => value.isEmpty ? '$labelText harus diisi' : null,
    };
  }

  static String? validateEmail(String value) {
    if (value.isEmpty) return 'Email harus diisi';
    final emailRegex = RegExp(r'^[\w.+-]+@[\w-]+\.[a-zA-Z]{2,}$');
    if (!emailRegex.hasMatch(value)) return 'Format email tidak valid';
    return null;
  }

  static String? validatePhone(String value) {
    if (value.isEmpty) return 'Nomor telepon harus diisi';
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 9 || digits.length > 15) {
      return 'Nomor telepon tidak valid';
    }
    if (!value.startsWith('08') && !value.startsWith('+628')) {
      return 'Gunakan format 08xxx atau +628xxx';
    }
    return null;
  }

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
  }

  void _onChanged() => setState(() {});

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      keyboardType: widget.type == AppTextFieldType.phone
          ? TextInputType.phone
          : widget.type == AppTextFieldType.email
              ? TextInputType.emailAddress
              : widget.keyboardType,
      inputFormatters: widget.type == AppTextFieldType.phone
          ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9+]'))]
          : widget.inputFormatters,
      decoration: InputDecoration(
        labelText: widget.labelText,
        hintText: widget.type == AppTextFieldType.phone
            ? (widget.hintText ?? '08xxx atau +628xxx')
            : widget.hintText,
        errorText: widget.errorText,
        prefixIcon: widget.prefixIcon,
        suffixIcon: widget.controller.text.isNotEmpty
            ? Padding(
                padding: const EdgeInsets.only(right: 16),
                child: GestureDetector(
                  onTap: () => widget.controller.clear(),
                  child: const Icon(Icons.close, size: 18),
                ),
              )
            : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(100)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(100),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(100),
          borderSide: const BorderSide(color: AppColors.primary600, width: 1.2),
        ),
      ),
    );
  }
}

class AppPasswordField extends StatefulWidget {
  const AppPasswordField({
    super.key,
    required this.controller,
    required this.labelText,
    this.hintText,
    this.errorText,
    this.minLength = 8,
  });

  final TextEditingController controller;
  final String labelText;
  final String? hintText;
  final String? errorText;
  final int minLength;

  String? validate() {
    final value = controller.text;
    if (value.isEmpty) return 'Password harus diisi';
    if (value.length < minLength) return 'Password minimal $minLength karakter';
    return null;
  }

  static String? validatePassword(String value, {int minLength = 8}) {
    if (value.isEmpty) return 'Password harus diisi';
    if (value.length < minLength) return 'Password minimal $minLength karakter';
    return null;
  }

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
  }

  void _onChanged() => setState(() {});

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      obscureText: _obscure,
      decoration: InputDecoration(
        labelText: widget.labelText,
        hintText: widget.hintText,
        errorText: widget.errorText,
        prefixIcon: const Padding(
          padding: EdgeInsets.only(left: 16, right: 12),
          child: Icon(Icons.lock_outline),
        ),
        suffixIcon: Padding(
          padding: const EdgeInsets.only(right: 24),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.controller.text.isNotEmpty) ...[
                GestureDetector(
                  onTap: () => widget.controller.clear(),
                  child: const Icon(Icons.close, size: 18),
                ),
                const SizedBox(width: 16),
              ],
              GestureDetector(
                onTap: () => setState(() => _obscure = !_obscure),
                child: Icon(
                  _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(100)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(100),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(100),
          borderSide: const BorderSide(color: AppColors.primary600, width: 1.2),
        ),
      ),
    );
  }
}
