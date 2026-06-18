import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class UbhiBranding extends StatefulWidget {
  const UbhiBranding({
    super.key,
    this.animate = true,
    this.textColor,
  });

  final bool animate;
  final Color? textColor;

  @override
  State<UbhiBranding> createState() => _UbhiBrandingState();
}

class _UbhiBrandingState extends State<UbhiBranding>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<Offset> _textOffset;
  late final Animation<double> _textOpacity;

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      final controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 980),
      );
      _controller = controller;

      _logoScale = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: controller,
          curve: const Interval(0.12, 0.62, curve: Curves.elasticOut),
        ),
      );

      _logoOpacity = CurvedAnimation(
        parent: controller,
        curve: const Interval(0.12, 0.45, curve: Curves.easeIn),
      );

      _textOffset = Tween<Offset>(
        begin: const Offset(-0.25, 0.0),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: controller,
          curve: const Interval(0.28, 0.78, curve: Curves.easeOutBack),
        ),
      );

      _textOpacity = CurvedAnimation(
        parent: controller,
        curve: const Interval(0.28, 0.68, curve: Curves.easeIn),
      );

      controller.forward();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final logo = Container(
      width: 46,
      height: 46,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      padding: const EdgeInsets.all(4),
      child: Image.asset(
        'assets/img/UBHI.png',
        fit: BoxFit.contain,
      ),
    );

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'UBHI',
          style: theme.textTheme.titleMedium?.copyWith(
            color: widget.textColor ?? AppColors.textPrimary,
            fontWeight: FontWeight.w900,
            fontSize: 18,
            letterSpacing: 0.5,
            height: 1.1,
          ),
        ),
        Text(
          'Universitas Bakti\nHusada Indonesia',
          style: theme.textTheme.bodySmall?.copyWith(
            color: widget.textColor?.withValues(alpha: 0.8) ?? AppColors.textSecondary,
            fontWeight: FontWeight.w600,
            fontSize: 10,
            height: 1.25,
          ),
        ),
      ],
    );

    if (widget.animate && _controller != null) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          FadeTransition(
            opacity: _logoOpacity,
            child: ScaleTransition(
              scale: _logoScale,
              child: logo,
            ),
          ),
          const SizedBox(width: 10),
          FadeTransition(
            opacity: _textOpacity,
            child: SlideTransition(
              position: _textOffset,
              child: text,
            ),
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        logo,
        const SizedBox(width: 10),
        text,
      ],
    );
  }
}
