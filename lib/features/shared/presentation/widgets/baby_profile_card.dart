import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_status_pill.dart';
import '../../../../core/widgets/app_surface_card.dart';
import '../../../../data/models/baby_profile.dart';

class BabyProfileCard extends StatelessWidget {
  const BabyProfileCard({super.key, required this.baby, this.trailing});

  final BabyProfile baby;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.primary100,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              AppIcons.baby,
              color: AppColors.primary700,
              size: 30,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(baby.name, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  'Usia ${baby.ageDays} hari',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
                AppStatusPill(
                  label: baby.categoryLabel,
                  backgroundColor: AppColors.primary50,
                  foregroundColor: AppColors.primary700,
                ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: AppSpacing.md),
            trailing!,
          ],
        ],
      ),
    );
  }
}
