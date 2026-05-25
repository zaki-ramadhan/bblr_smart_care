import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../application/app_controller.dart';
import '../../../../application/app_scope.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/navigation/app_tab.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_loading_state.dart';
import '../../../../core/widgets/app_shell_scaffold.dart';
import '../../../../data/models/baby_profile.dart';
import '../../../../data/models/weight_entry.dart';
import '../../../shared/presentation/widgets/baby_profile_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.watch(context);
    final baby = controller.baby;
    final latestEntry = controller.latestEntry;

    return AppShellScaffold(
      currentTab: AppTab.home,
      title: 'Beranda',
      subtitle:
          'Monitoring mingguan berat badan bayi BBLR dengan alur yang sederhana.',
      body: _buildBody(
        context,
        controller: controller,
        baby: baby,
        latestEntry: latestEntry,
      ),
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required AppController controller,
    required BabyProfile? baby,
    required WeightEntry? latestEntry,
  }) {
    if (controller.isLoading && !controller.hasLoaded) {
      return const AppLoadingState();
    }

    if (controller.hasLoadError && (baby == null || !baby.hasIdentity)) {
      return AppEmptyState(
        title: 'Data gagal dimuat',
        description: 'Terjadi masalah saat memuat data. Periksa koneksi internet Anda lalu coba lagi.',
        actionLabel: 'Muat Ulang',
        onAction: controller.retryLoad,
      );
    }

    if (baby == null || !baby.hasIdentity) {
      return AppEmptyState(
        title: 'Data bayi belum ada',
        description: 'Tambahkan data bayi terlebih dahulu agar beranda dapat menampilkan informasi pemantauan.',
        actionLabel: 'Lengkapi Data Bayi',
        onAction: () => controller.setTab(AppTab.profile),
      );
    }

    if (latestEntry == null) {
      return AppEmptyState(
        title: 'Belum ada catatan timbang',
        description: 'Catat berat badan ${baby.name} minggu ini untuk mulai memantau perkembangannya.',
        actionLabel: 'Catat Timbang Pertama',
        onAction: () => controller.setTab(AppTab.weight),
      );
    }

    final latestDate = DateFormat('dd MMM yyyy').format(latestEntry.measuredAt);
    final gainGram = controller.previousEntry != null ? controller.latestGainGram : null;
    final averageGain = controller.averageWeeklyGainGram;

    return Column(
      children: [
        BabyProfileCard(baby: baby),
        const SizedBox(height: AppSpacing.md),
        _WeightCard(
          weightGram: latestEntry.weightGram,
          date: latestDate,
        ),
        const SizedBox(height: AppSpacing.md),
        _GainCard(
          gainGram: gainGram,
          note: latestEntry.note,
          previousWeightGram: controller.previousEntry?.weightGram,
          currentWeightGram: latestEntry.weightGram,
          averageGain: averageGain,
          weekCount: controller.entries.length - 1,
        ),
        const SizedBox(height: AppSpacing.md),
        _TargetCard(
          baby: baby,
          gainGram: gainGram,
          onCatatTimbang: () => controller.setTab(AppTab.weight),
        ),
        const SizedBox(height: AppSpacing.md),
        _EducationBanner(),
      ],
    );
  }
}

class _WeightCard extends StatelessWidget {
  const _WeightCard({required this.weightGram, required this.date});

  final int weightGram;
  final String date;

  @override
  Widget build(BuildContext context) {
    return _HomeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Berat badan terakhir',
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 12),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '$weightGram',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const WidgetSpan(child: SizedBox(width: 6)),
                TextSpan(
                  text: 'gram',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w400,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(date, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _GainCard extends StatelessWidget {
  const _GainCard({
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

    return _HomeCard(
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
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: AppColors.textPrimary,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                if (previousWeightGram != null)
                  Text(
                    'Minggu lalu $previousWeightGram g → Minggu ini $currentWeightGram g',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textMuted,
                        ),
                  )
                else
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                if (weekCount > 0) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Rata-rata: ${averageGain.toStringAsFixed(0)} gram/minggu ($weekCount minggu)',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textMuted,
                        ),
                  ),
                ],
                if (gainGram != null && gainGram != 0 && note.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    note,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TargetCard extends StatelessWidget {
  const _TargetCard({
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

    // Progress: 0..1 clamped, target range is min..max
    final progress = max > 0 ? (gain / max).clamp(0.0, 1.0) : 0.0;
    final targetMin = min / max; // where the "min" threshold sits on the bar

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

    return _HomeCard(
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
                          child: Text(
                            '$min–$max gram/minggu',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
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
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                    color: barColor,
                                    fontWeight: FontWeight.w600),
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
              // Background track
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              // Min threshold marker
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
              // Progress fill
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
                  textStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EducationBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.of(context).pushNamed('/education'),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.primary700, AppColors.primary500],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.play_lesson_rounded,
                  color: Colors.white, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Edukasi Digital',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 15)),
                  const SizedBox(height: 2),
                  Text('Video panduan perawatan bayi BBLR',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                color: Colors.white, size: 16),
          ],
        ),
      ),
    );
  }
}

class _HomeCard extends StatelessWidget {
  const _HomeCard({required this.child, this.color, this.borderColor});

  final Widget child;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color ?? AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor ?? AppColors.border),
      ),
      child: child,
    );
  }
}
