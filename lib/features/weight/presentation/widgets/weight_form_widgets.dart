import 'package:flutter/material.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';

class FieldLabel extends StatelessWidget {
  const FieldLabel({super.key, required this.label, this.required = false});

  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) {
    if (!required) {
      return Text(label, style: Theme.of(context).textTheme.bodyMedium);
    }
    return RichText(
      text: TextSpan(
        style: Theme.of(context).textTheme.bodyMedium,
        children: [
          TextSpan(text: label),
          const TextSpan(
            text: ' *',
            style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class PickerTrigger extends StatelessWidget {
  const PickerTrigger({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.errorText,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hasError ? scheme.error : scheme.outline,
              ),
            ),
            child: Row(
              children: [
                Icon(icon, size: 18, color: hasError ? scheme.error : null),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: Text(label)),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 14),
            child: Text(
              errorText!,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: scheme.error),
            ),
          ),
        ],
      ],
    );
  }
}
