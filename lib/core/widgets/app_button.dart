import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

enum AppButtonType { filled, outlined }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.onPressed,
    required this.text,
    this.isLoading = false,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.borderRadius = 100,
    this.padding,
  }) : type = AppButtonType.filled;

  const AppButton.outlined({
    super.key,
    required this.onPressed,
    required this.text,
    this.isLoading = false,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.borderRadius = 100,
    this.padding,
  }) : type = AppButtonType.outlined;

  final VoidCallback? onPressed;
  final String text;
  final AppButtonType type;
  final bool isLoading;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final resolvedBgColor = backgroundColor ??
        (type == AppButtonType.filled
            ? AppColors.primary600
            : Colors.transparent);

    final resolvedFgColor = foregroundColor ??
        (type == AppButtonType.filled
            ? AppColors.textOnDark
            : AppColors.primary700);

    final buttonPadding = padding ?? const EdgeInsets.symmetric(horizontal: 18, vertical: 15);

    final Widget labelWidget = isLoading
        ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(resolvedFgColor),
            ),
          )
        : Text(
            text,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          );

    final Widget child = icon != null && !isLoading
        ? Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18),
              const SizedBox(width: 8),
              labelWidget,
            ],
          )
        : labelWidget;

    final overlayColor = WidgetStateProperty.resolveWith<Color?>((states) {
      if (states.contains(WidgetState.pressed)) {
        return type == AppButtonType.filled
            ? (resolvedBgColor == Colors.transparent || resolvedBgColor == AppColors.primary50
                ? AppColors.primary100.withValues(alpha: 0.4)
                : Colors.black.withValues(alpha: 0.12))
            : AppColors.primary100.withValues(alpha: 0.4);
      }
      if (states.contains(WidgetState.hovered)) {
        return type == AppButtonType.filled
            ? (resolvedBgColor == Colors.transparent || resolvedBgColor == AppColors.primary50
                ? AppColors.primary50.withValues(alpha: 0.6)
                : Colors.white.withValues(alpha: 0.08))
            : AppColors.primary50.withValues(alpha: 0.6);
      }
      return null;
    });

    if (type == AppButtonType.outlined) {
      return OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: resolvedFgColor,
          backgroundColor: resolvedBgColor,
          padding: buttonPadding,
          minimumSize: const Size.fromHeight(50),
          side: BorderSide(
            color: foregroundColor ?? AppColors.primary600,
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ).copyWith(
          overlayColor: overlayColor,
        ),
        child: child,
      );
    }

    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        foregroundColor: resolvedFgColor,
        backgroundColor: resolvedBgColor,
        padding: buttonPadding,
        elevation: 0,
        minimumSize: const Size.fromHeight(50),
        disabledBackgroundColor: AppColors.primary100,
        disabledForegroundColor: AppColors.textMuted,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ).copyWith(
        overlayColor: overlayColor,
      ),
      child: child,
    );
  }
}
