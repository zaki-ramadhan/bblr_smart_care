import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

abstract final class AppFeedback {
  static Future<void> showSuccess(BuildContext context, String message) {
    return _show(
      context,
      message: message,
      icon: Icons.check_circle_rounded,
      color: AppColors.success,
    );
  }

  static Future<void> showInfo(BuildContext context, String message) {
    return _show(
      context,
      message: message,
      icon: Icons.info_rounded,
      color: AppColors.primary700,
    );
  }

  static Future<void> showError(BuildContext context, String message) {
    return _show(
      context,
      message: message,
      icon: Icons.error_rounded,
      color: AppColors.danger,
    );
  }

  static Future<void> _show(
    BuildContext context, {
    required String message,
    required IconData icon,
    required Color color,
  }) {
    return Flushbar<void>(
      messageText: Text(
        message,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: AppColors.textOnDark),
      ),
      icon: Icon(icon, color: AppColors.textOnDark, size: 22),
      duration: const Duration(milliseconds: 1700),
      flushbarPosition: FlushbarPosition.TOP,
      margin: const EdgeInsets.all(16),
      borderRadius: BorderRadius.circular(12),
      backgroundColor: color,
      animationDuration: const Duration(milliseconds: 250),
    ).show(context);
  }
}
