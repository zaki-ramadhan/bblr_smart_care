import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

/// Singleton service untuk menampilkan notifikasi dari ATAS.
/// Menggunakan sistem Overlay yang 100% AMAN dari Navigator Lock/Crash.
class UploadNotificationService {
  UploadNotificationService._();
  static final instance = UploadNotificationService._();

  final navigatorKey = GlobalKey<NavigatorState>();
  final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

  OverlayEntry? _overlayEntry;

  void showLoading(String message) => _show(
        message: message,
        icon: Icons.hourglass_top_rounded,
        color: AppColors.primary600,
        isProgress: true,
        duration: const Duration(minutes: 5),
      );

  void showSuccess(String message) => _show(
        message: message,
        icon: Icons.check_circle_rounded,
        color: AppColors.success,
        duration: const Duration(seconds: 4),
      );

  void showError(String message) => _show(
        message: message,
        icon: Icons.error_rounded,
        color: AppColors.danger,
        duration: const Duration(seconds: 5),
      );

  void dismiss() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _show({
    required String message,
    required IconData icon,
    required Color color,
    required Duration duration,
    bool isProgress = false,
  }) {
    final overlay = navigatorKey.currentState?.overlay;
    if (overlay == null) return;

    dismiss();

    _overlayEntry = OverlayEntry(
      builder: (context) => _AnimatedNotification(
        key: const ValueKey('upload_notification_overlay'),
        message: message,
        icon: icon,
        color: color,
        isProgress: isProgress,
        duration: duration,
        onDismiss: () => dismiss(),
      ),
    );

    overlay.insert(_overlayEntry!);
  }
}

class _AnimatedNotification extends StatefulWidget {
  const _AnimatedNotification({
    super.key,
    required this.message,
    required this.icon,
    required this.color,
    required this.isProgress,
    required this.duration,
    required this.onDismiss,
  });

  final String message;
  final IconData icon;
  final Color color;
  final bool isProgress;
  final Duration duration;
  final VoidCallback onDismiss;

  @override
  State<_AnimatedNotification> createState() => _AnimatedNotificationState();
}

class _AnimatedNotificationState extends State<_AnimatedNotification> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _offsetAnimation = Tween<Offset>(
      begin: const Offset(0, -1.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    ));

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _controller.forward();

    Future.delayed(widget.duration, () {
      if (mounted) {
        _controller.reverse().then((_) => widget.onDismiss());
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 10,
      left: 16,
      right: 16,
      child: SlideTransition(
        position: _offsetAnimation,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Material(
            color: Colors.transparent,
            child: _NotificationCard(
              message: widget.message,
              icon: widget.icon,
              color: widget.color,
              isProgress: widget.isProgress,
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.message,
    required this.icon,
    required this.color,
    this.isProgress = false,
  });

  final String message;
  final IconData icon;
  final Color color;
  final bool isProgress;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          isProgress
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Icon(icon, color: Colors.white, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
