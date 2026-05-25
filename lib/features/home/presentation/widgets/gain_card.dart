import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import 'home_card.dart';

class GainCard extends StatelessWidget {
  const GainCard({
    super.key,
    required this.gainGram,
    required this.note,
    required this.currentWeightGram,
    required this.averageGain,
    required this.weekCount,
    this.previousWeightGram,
  });

  final int? gainGram;
  final String note;
  final int currentWeightGram;
  final int? previousWeightGram;
  final double averageGain;
  final int weekCount;

  @override
  Widget build(BuildContext context) {
    final Color color;
    final IconData icon;
    final String label;
    final String subtitle;

    if (gainGram == null) {
      color = AppColors.textSecondary;
      icon = Icons.remove_rounded;
      label = '0';
      subtitle = 'Belum ada data pembanding';
    } else if (gainGram! > 0) {
      color = AppColors.success;
      icon = Icons.trending_up_rounded;
      label = '+$gainGram';
      subtitle = 'Naik dari penimbangan minggu lalu';
    } else if (gainGram! < 0) {
      color = AppColors.danger;
      icon = Icons.trending_down_rounded;
      label = '$gainGram';
      subtitle = 'Turun dari penimbangan minggu lalu';
    } else {
      color = AppColors.textSecondary;
      icon = Icons.trending_flat_rounded;
      label = '0';
      subtitle = 'Stagnan dari penimbangan minggu lalu';
    }

    return HomeCard(
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Kenaikan berat minggu ini',
                    style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 4),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: label,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(color: color),
                      ),
                      const WidgetSpan(child: SizedBox(width: 4)),
                      TextSpan(
                        text: 'gram',
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                if (previousWeightGram != null)
                  Text(
                    'Minggu lalu $previousWeightGram g → Minggu ini $currentWeightGram g',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: AppColors.textMuted),
                  )
                else
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                if (weekCount > 0) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Rata-rata: ${averageGain.toStringAsFixed(0)} gram/minggu ($weekCount minggu)',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: AppColors.textMuted),
                  ),
                ],
                if (gainGram != null && gainGram != 0 && note.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(note, style: Theme.of(context).textTheme.bodySmall),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
