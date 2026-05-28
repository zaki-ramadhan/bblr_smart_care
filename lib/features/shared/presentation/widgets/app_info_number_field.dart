import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import 'app_text_field.dart';

class AppInfoNumberField extends StatelessWidget {
  const AppInfoNumberField({
    super.key,
    required this.controller,
    required this.labelText,
    required this.helperText,
    this.hintText,
    this.prefixIcon,
    this.errorText,
  });

  final TextEditingController controller;
  final String labelText;
  final String helperText;
  final String? hintText;
  final Widget? prefixIcon;
  final String? errorText;

  static String? validateRequiredWholeNumber(
    String value, {
    required String fieldLabel,
    int min = 0,
    int? max,
  }) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return '$fieldLabel harus diisi';
    }

    final parsed = int.tryParse(trimmed);
    if (parsed == null) {
      return '$fieldLabel harus berupa angka bulat';
    }
    if (parsed < min) {
      return '$fieldLabel minimal $min';
    }
    if (max != null && parsed > max) {
      return '$fieldLabel maksimal $max';
    }
    return null;
  }

  static String? validateOptionalWholeNumber(
    String value, {
    required String fieldLabel,
    int min = 0,
    int? max,
  }) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    return validateRequiredWholeNumber(
      trimmed,
      fieldLabel: fieldLabel,
      min: min,
      max: max,
    );
  }

  static String normalizeLegacyValue(
    String? value, {
    Map<String, String> legacyMap = const {},
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty || trimmed == 'Belum diisi') {
      return '';
    }
    if (RegExp(r'^\d+$').hasMatch(trimmed)) {
      return trimmed;
    }
    return legacyMap[trimmed] ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppTextField(
          controller: controller,
          labelText: labelText,
          hintText: hintText,
          prefixIcon: prefixIcon,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          errorText: errorText,
        ),
        const SizedBox(height: 8),
        Text(
          helperText,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.textMuted,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
