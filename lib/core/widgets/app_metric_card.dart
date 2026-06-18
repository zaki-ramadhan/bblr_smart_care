import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import 'app_surface_card.dart';

class AppMetricCard extends StatelessWidget {
  const AppMetricCard({
    super.key,
    required this.label,
    this.value,
    required this.caption,
    this.valueColor,
    this.valueStyle,
    this.valueWidget,
    this.badge,
  });

  final String label;
  final String? value;
  final Widget? valueWidget;
  final String caption;
  final Color? valueColor;
  final TextStyle? valueStyle;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodyMedium),
              if (badge != null) badge!,
            ],
          ),
          const SizedBox(height: 12),
          valueWidget ??
              Text(
                value ?? '-',
                style: valueStyle ??
                    Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: valueColor,
                        ),
              ),
          const SizedBox(height: AppSpacing.xs),
          Text(caption, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
