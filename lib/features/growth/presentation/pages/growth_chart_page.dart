import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../application/app_scope.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/navigation/app_tab.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_loading_state.dart';
import '../../../../core/widgets/app_metric_card.dart';
import '../../../../core/widgets/app_shell_scaffold.dart';
import '../../../../core/widgets/app_surface_card.dart';
import '../../../../data/models/weight_entry.dart';

class GrowthChartPage extends StatefulWidget {
  const GrowthChartPage({super.key});

  @override
  State<GrowthChartPage> createState() => _GrowthChartPageState();
}

class _GrowthChartPageState extends State<GrowthChartPage> {
  // Filter dalam satuan minggu (jumlah entry yang ditampilkan)
  int _selectedWeeks = 4;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.watch(context);
    final entries = _filteredEntries(controller.entries);

    return AppShellScaffold(
      currentTab: AppTab.growth,
      title: 'Grafik Pertumbuhan',
      subtitle:
          'Pantau tren kenaikan mingguan dengan visual yang fokus dan mudah dibaca.',
      body: controller.isLoading && !controller.hasLoaded
          ? const AppLoadingState()
          : controller.hasLoadError && entries.isEmpty
          ? AppEmptyState(
              title: 'Data gagal dimuat',
              description: 'Terjadi masalah saat memuat data. Periksa koneksi internet Anda lalu coba lagi.',
              actionLabel: 'Muat Ulang',
              onAction: controller.retryLoad,
            )
          : entries.isEmpty
          ? AppEmptyState(
              title: 'Belum ada data timbang',
              description: 'Grafik akan terbentuk setelah Anda mencatat berat badan bayi minimal satu kali.',
              actionLabel: 'Catat Timbang Sekarang',
              onAction: () => controller.setTab(AppTab.weight),
            )
          : Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8EDEB),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      for (final weeks in const [4, 8, 12])
                        _RangeChip(
                          label: '$weeks Minggu',
                          selected: _selectedWeeks == weeks,
                          onTap: () => setState(() => _selectedWeeks = weeks),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppSurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Grafik kenaikan berat badan mingguan',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '(gram)',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SizedBox(
                        height: 220,
                        child: Builder(builder: (context) {
                          final weights = entries.map((e) => e.weightGram.toDouble()).toList();
                          final minW = weights.reduce((a, b) => a < b ? a : b);
                          final maxW = weights.reduce((a, b) => a > b ? a : b);
                          final range = (maxW - minW).clamp(50.0, double.infinity);
                          final pad = range * 0.2;
                          return LineChart(
                            LineChartData(
                              minX: 0,
                              maxX: (entries.length - 1).toDouble(),
                              minY: minW - pad,
                              maxY: maxW + pad,
                            borderData: FlBorderData(show: false),
                            gridData: FlGridData(
                              drawVerticalLine: false,
                              getDrawingHorizontalLine: (_) =>
                                  const FlLine(color: AppColors.border),
                            ),
                            titlesData: FlTitlesData(
                              rightTitles: const AxisTitles(),
                              topTitles: const AxisTitles(),
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 52,
                                  getTitlesWidget: (value, meta) => Text(
                                    value.toInt().toString(),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                ),
                              ),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 32,
                                  interval: 1,
                                  getTitlesWidget: (value, meta) {
                                    final index = value.toInt();
                                    if (index < 0 || index >= entries.length) {
                                      return const SizedBox.shrink();
                                    }
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Text(
                                        'Mg ${index + 1}',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            lineBarsData: [
                              LineChartBarData(
                                isCurved: true,
                                color: AppColors.chartPrimary,
                                barWidth: 4,
                                dotData: const FlDotData(show: true),
                                spots: [
                                  for (var i = 0; i < entries.length; i++)
                                    FlSpot(
                                      i.toDouble(),
                                      entries[i].weightGram.toDouble(),
                                    ),
                                ],
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: AppColors.primary100.withValues(
                                    alpha: 0.45,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                        }),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: AppMetricCard(
                        label: 'BB awal',
                        value: '${entries.first.weightGram} gram',
                        caption: 'Minggu 1',
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: AppMetricCard(
                        label: 'BB terakhir',
                        value: '${entries.last.weightGram} gram',
                        caption: 'Minggu ${entries.length}',
                      ),
                    ),
                  ],
                ),
                if (entries.length >= 2) ...[
                  const SizedBox(height: AppSpacing.md),
                  Builder(builder: (context) {
                    final totalGain = entries.last.weightGram - entries.first.weightGram;
                    final weekCount = entries.length - 1;
                    final avg = totalGain / weekCount;
                    return AppMetricCard(
                      label: 'Rata-rata kenaikan',
                      value: '${avg.toStringAsFixed(0)} gram/minggu',
                      caption: 'Total $totalGain gram dalam $weekCount minggu',
                    );
                  }),
                ],
              ],
            ),
    );
  }

  List<WeightEntry> _filteredEntries(List<WeightEntry> source) {
    if (source.isEmpty) return source;
    // Ambil N entry terakhir sesuai filter minggu
    if (source.length <= _selectedWeeks) return source;
    return source.sublist(source.length - _selectedWeeks);
  }
}

class _RangeChip extends StatelessWidget {
  const _RangeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary600 : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: selected ? AppColors.textOnDark : AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
