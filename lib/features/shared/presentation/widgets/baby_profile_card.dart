import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/baby_profile.dart';

class BabyProfileCard extends StatelessWidget {
  const BabyProfileCard({super.key, required this.baby, this.trailing});

  final BabyProfile baby;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD7E0DE), width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: SizedBox(
        height: 180,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              right: 0,
              top: -20,
              bottom: 0,
              width: 320,
              child: Transform.flip(
                flipX: true,
                child: Image.asset(
                  'assets/img/baby.jpg',
                  fit: BoxFit.cover,
                  alignment: const Alignment(0.0, -0.6),
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFFFBFCFC),
                      const Color(0xFFFBFCFC),
                      const Color(0xFFFBFCFC).withValues(alpha: 0.75),
                      const Color(0xFFFBFCFC).withValues(alpha: 0.2),
                      const Color(0xFFFBFCFC).withValues(alpha: 0.05),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.35, 0.65, 0.88, 0.95, 1.0],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    baby.name,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Usia ${baby.ageDays} hari',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                  ),
                  const SizedBox(height: 10),
                  _Chip(label: baby.categoryLabel),
                  if (trailing != null) ...[
                    const SizedBox(height: 6),
                    trailing!,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.primary100,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.primary700,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
      ),
    );
  }
}
