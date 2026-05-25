import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../data/models/baby_profile.dart';
import 'home_card.dart';

class TargetCard extends StatelessWidget {
  const TargetCard({
    super.key,
    required this.baby,
    required this.gainGram,
    required this.onCatatTimbang,
  });

  final BabyProfile baby;
  final int? gainGram;
  final VoidCallback onCatatTimbang;

  @override
  Widget build(BuildContext context) {
    final min = baby.targetMinGainGram;
    final max = baby.targetMaxGainGram;
    final gain = gainGram ?? 0;

    final progress = max > 0 ? (gain / max).clamp(0.0, 1.0) : 0.0;
    final targetMin = min / max;

    final Color barColor;
    final String statusLabel;
    if (gainGram == null) {
      barColor = AppColors.border;
      statusLabel = 'Belum ada data';
    } else if (gain >= min && gain <= max) {
      barColor = AppColors.success;
      statusLabel = 'Tercapai';
    } else if (gain > max) {
      barColor = AppColors.info;
      statusLabel = 'Melebihi target';
    } else {
      barColor = AppColors.danger;
      statusLabel = 'Belum tercapai';
    }

    return HomeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.secondary100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.flag_outlined,
                    color: AppColors.secondary700, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Target kenaikan mingguan',
                        style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: Text('$min–$max gram/minggu',
                              style: Theme.of(context).textTheme.titleMedium),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: barColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            statusLabel,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: barColor,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Stack(
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              if (max > 0)
                Positioned(
                  left: MediaQuery.of(context).size.width * targetMin * 0.72,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 2,
                    decoration: BoxDecoration(
                      color: AppColors.textMuted,
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),
              FractionallySizedBox(
                widthFactor: progress,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: barColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            gainGram != null
                ? 'Kenaikan minggu ini: $gain gram dari target $min–$max gram'
                : 'Catat timbang minggu ini untuk melihat progres',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: AppColors.textMuted),
          ),
          if (gainGram == null) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onCatatTimbang,
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text('Catat Timbang Minggu Ini'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  textStyle: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
