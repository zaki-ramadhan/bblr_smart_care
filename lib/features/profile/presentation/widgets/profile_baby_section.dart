import 'package:flutter/material.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_surface_card.dart';
import '../../../../data/models/baby_profile.dart';
import 'edit_baby_sheet.dart';

class ProfileBabySection extends StatelessWidget {
  const ProfileBabySection({super.key, required this.baby});

  final BabyProfile? baby;

  @override
  Widget build(BuildContext context) {
    final hasBaby = baby?.hasIdentity == true;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Data Bayi', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        hasBaby
            ? AppSurfaceCard(
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: AppColors.primary100,
                      child: Icon(AppIcons.baby, color: AppColors.primary700),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            baby!.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            '${baby!.ageDays} hari • ${baby!.categoryLabel}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            : AppSurfaceCard(
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: AppColors.primary50,
                      child: Icon(AppIcons.baby, color: AppColors.textMuted),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        'Belum ada data bayi',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => EditBabySheet(existing: hasBaby ? baby : null),
            ),
            icon: Icon(hasBaby ? Icons.edit_outlined : Icons.add),
            label: Text(hasBaby ? 'Edit Data Bayi' : 'Tambah Data Bayi'),
            style: ElevatedButton.styleFrom(
              textStyle: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
      ],
    );
  }
}
