import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// Singleton service untuk menampilkan notifikasi dari atas (Flushbar)
/// dari mana saja via navigatorKey — konsisten dengan AppFeedback.
class UploadNotificationService {
  UploadNotificationService._();
  static final instance = UploadNotificationService._();

  // Masih dibutuhkan oleh MaterialApp untuk scaffoldMessengerKey
  final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
  final navigatorKey = GlobalKey<NavigatorState>();

  BuildContext? get _context => navigatorKey.currentContext;

  Flushbar<void>? _current;

  void showLoading(String message) => _show(
        message: message,
        icon: Icons.hourglass_top_rounded,
        color: AppColors.primary600,
        duration: const Duration(minutes: 10),
        showProgressIndicator: true,
      );

  void showSuccess(String message) => _show(
        message: message,
        icon: Icons.check_circle_rounded,
        color: AppColors.success,
        duration: const Duration(seconds: 3),
      );

  void showError(String message) => _show(
        message: message,
        icon: Icons.error_rounded,
        color: AppColors.danger,
        duration: const Duration(seconds: 4),
      );

  void dismiss() {
    _current?.dismiss();
    _current = null;
  }

  void _show({
    required String message,
    required IconData icon,
    required Color color,
    required Duration duration,
    bool showProgressIndicator = false,
  }) {
    final ctx = _context;
    if (ctx == null) return;

    _current?.dismiss();

    _current = Flushbar<void>(
      messageText: Text(
        message,
        style: const TextStyle(color: AppColors.textOnDark),
      ),
      icon: showProgressIndicator
          ? Center(
              child: SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.textOnDark),
                ),
              ),
            )
          : Icon(icon, color: AppColors.textOnDark, size: 22),
      duration: duration,
      flushbarPosition: FlushbarPosition.TOP,
      margin: const EdgeInsets.all(16),
      borderRadius: BorderRadius.circular(12),
      backgroundColor: color,
      animationDuration: const Duration(milliseconds: 250),
    )..show(ctx);
  }
}
