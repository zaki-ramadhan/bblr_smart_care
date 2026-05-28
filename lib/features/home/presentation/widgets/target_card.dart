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
    final String guidance;
    final IconData statusIcon;

    if (gainGram == null) {
      barColor = AppColors.border;
      statusLabel = 'Belum ada data';
      guidance = 'Catat berat badan minggu ini untuk memantau target ${baby.name}.';
      statusIcon = Icons.help_outline_rounded;
    } else if (gain >= min && gain <= max) {
      barColor = AppColors.success;
      statusLabel = 'Tercapai';
      guidance = 'Hebat! Kenaikan berat badan si kecil sudah sesuai target. Pertahankan pola makannya.';
      statusIcon = Icons.check_circle_outline_rounded;
    } else if (gain > max) {
      barColor = AppColors.info;
      statusLabel = 'Sangat Baik';
      guidance = 'Pertumbuhan si kecil sangat pesat minggu ini. Teruskan asupan nutrisi optimalnya.';
      statusIcon = Icons.stars_rounded;
    } else if (gain >= min * 0.7) {
      barColor = AppColors.warning;
      statusLabel = 'Hampir Tercapai';
      guidance = 'Sedikit lagi mencapai target minimum. Tingkatkan sedikit lagi intensitas asupannya.';
      statusIcon = Icons.trending_up_rounded;
    } else {
      barColor = AppColors.danger;
      statusLabel = 'Perlu Perhatian';
      guidance = 'Kenaikan masih di bawah target. Usahakan tingkatkan intensitas menyusui dan pantau terus.';
      statusIcon = Icons.error_outline_rounded;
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
                    Text(
                      'Target kenaikan mingguan',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 16, // Naik dari 14
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '$min–$max gram/minggu',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 20,
                                ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: barColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(statusIcon, size: 14, color: barColor),
                              const SizedBox(width: 4),
                              Text(
                                statusLabel,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: barColor,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13,
                                      letterSpacing: 0.4,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Segmented Gauge Visualization
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final maxDisplay = (max > 0 ? max : 250).toDouble();
              final limit = (gain > maxDisplay ? gain : maxDisplay) * 1.25;
              
              final pointerX = (gain / limit).clamp(0.0, 1.0) * width;
              final targetLeft = (min / limit).clamp(0.0, 1.0) * width;
              final targetRight = (maxDisplay / limit).clamp(0.0, 1.0) * width;

              return SizedBox(
                height: 60,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // 1. Background Bar Segments
                    Positioned(
                      top: 22,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 14,
                        decoration: BoxDecoration(
                          color: AppColors.border.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(7),
                          child: Row(
                            children: [
                              // Red Zone (Under Target)
                              Container(width: targetLeft, color: AppColors.danger.withValues(alpha: 0.1)),
                              // Green Zone (Target)
                              Container(width: targetRight - targetLeft, color: AppColors.success.withValues(alpha: 0.2)),
                              // Blue Zone (Over)
                              Expanded(child: Container(color: AppColors.info.withValues(alpha: 0.1))),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // 2. Target Range Border
                    Positioned(
                      top: 22,
                      left: targetLeft,
                      width: targetRight - targetLeft,
                      child: Container(
                        height: 14,
                        decoration: BoxDecoration(
                          border: Border.symmetric(
                            vertical: BorderSide(color: AppColors.success.withValues(alpha: 0.5), width: 1.5),
                          ),
                        ),
                      ),
                    ),
                    // 3. Current Gain Pointer & Label
                    Positioned(
                      left: pointerX - 30,
                      top: 0,
                      width: 60,
                      child: Column(
                        children: [
                          Text(
                            '${gain}g',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: barColor,
                              fontWeight: FontWeight.w900,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          Icon(Icons.arrow_drop_down_rounded, color: barColor, size: 28),
                        ],
                      ),
                    ),
                    // 4. Tick Labels
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('0', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 12)),
                          Text('${limit.toInt()}', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 12)),
                        ],
                      ),
                    ),
                    if (max > 0) ...[
                      Positioned(bottom: 0, left: targetLeft - 12, child: Text('$min', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 12, fontWeight: FontWeight.bold))),
                      Positioned(bottom: 0, left: targetRight - 12, child: Text('$max', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 12, fontWeight: FontWeight.bold))),
                    ],
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Text(
            guidance,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: gainGram != null ? AppColors.textPrimary : AppColors.textMuted,
                  fontSize: 14,
                  fontWeight: gainGram != null ? FontWeight.w500 : FontWeight.w400,
                  height: 1.4,
                ),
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
