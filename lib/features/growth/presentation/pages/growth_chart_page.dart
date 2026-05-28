import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../application/app_scope.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/navigation/app_tab.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_loading_state.dart';
import '../../../../core/widgets/app_metric_card.dart';
import '../../../../core/widgets/app_shell_scaffold.dart';
import '../../../../core/widgets/app_surface_card.dart';
import '../models/growth_chart_series.dart';

class GrowthChartPage extends StatefulWidget {
  const GrowthChartPage({super.key});

  @override
  State<GrowthChartPage> createState() => _GrowthChartPageState();
}

class _GrowthChartPageState extends State<GrowthChartPage> {
  int _selectedWeeks = 4;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.watch(context);
    final series = buildGrowthChartSeries(
      controller.entries,
      selectedWeeks: _selectedWeeks,
    );

    return AppShellScaffold(
      currentTab: AppTab.growth,
      title: 'Grafik Pertumbuhan',
      subtitle:
          'Pantau tren kenaikan mingguan dengan visual yang fokus dan mudah dibaca.',
      body: controller.isLoading && !controller.hasLoaded
          ? const AppLoadingState()
          : controller.hasLoadError && controller.entries.isEmpty
          ? AppEmptyState(
              title: 'Data gagal dimuat',
              description:
                  'Terjadi masalah saat memuat data. Periksa koneksi internet Anda lalu coba lagi.',
              actionLabel: 'Muat Ulang',
              onAction: controller.retryLoad,
            )
          : series.isEmpty
          ? AppEmptyState(
              title: 'Belum ada data timbang',
              description:
                  'Grafik akan terbentuk setelah Anda mencatat berat badan bayi minimal satu kali.',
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
                        _buildChartSubtitle(series),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SizedBox(
                        height: 220,
                        child: _GrowthLineChart(
                          series: series,
                          labelBuilder: _bottomLabelForWeek,
                        ),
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
                        value: '${series.firstPoint!.weightGram} gram',
                        caption: _formatDate(series.firstPoint!.measuredAt),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: AppMetricCard(
                        label: 'BB terakhir',
                        value: '${series.lastPoint!.weightGram} gram',
                        caption: _formatDate(series.lastPoint!.measuredAt),
                      ),
                    ),
                  ],
                ),
                if (series.hasEnoughDataForTrend) ...[
                  const SizedBox(height: AppSpacing.md),
                  AppMetricCard(
                    label: 'Rata-rata kenaikan',
                    valueWidget: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        RichText(
                          text: TextSpan(
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                            children: [
                              TextSpan(
                                text:
                                    '${series.averageWeeklyGainGram.toStringAsFixed(0)} gram',
                                style: TextStyle(
                                  color: series.averageWeeklyGainGram > 0
                                      ? AppColors.success
                                      : (series.averageWeeklyGainGram < 0
                                          ? AppColors.danger
                                          : AppColors.textPrimary),
                                ),
                              ),
                              TextSpan(
                                text: ' /minggu',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.normal,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        if (series.averageWeeklyGainGram != 0)
                          Icon(
                            series.averageWeeklyGainGram > 0
                                ? Icons.trending_up_rounded
                                : Icons.trending_down_rounded,
                            size: 32,
                            color: series.averageWeeklyGainGram > 0
                                ? AppColors.success
                                : AppColors.danger,
                          ),
                      ],
                    ),
                    caption:
                        'Total ${series.totalGainGram} gram dalam ${series.elapsedWeeks} minggu',
                  ),
                ],
              ],
            ),
    );
  }

  String _buildChartSubtitle(GrowthChartSeries series) {
    if (series.firstPoint == null || series.lastPoint == null) {
      return '(gram)';
    }
    return '${_formatDate(series.firstPoint!.measuredAt)} - ${_formatDate(series.lastPoint!.measuredAt)}';
  }

  String _bottomLabelForWeek(int weekIndex, int selectedWeeks) {
    final labelStep = selectedWeeks <= 4
        ? 1
        : selectedWeeks <= 8
        ? 2
        : 4;
    final isVisible =
        weekIndex == 0 ||
        weekIndex == selectedWeeks - 1 ||
        weekIndex % labelStep == 0;
    return isVisible ? 'Mg ${weekIndex + 1}' : '';
  }

  String _formatDate(DateTime value) {
    return DateFormat('dd MMM', 'id_ID').format(value);
  }
}

class _GrowthLineChart extends StatelessWidget {
  const _GrowthLineChart({required this.series, required this.labelBuilder});

  final GrowthChartSeries series;
  final String Function(int weekIndex, int selectedWeeks) labelBuilder;

  @override
  Widget build(BuildContext context) {
    final weights = series.points
        .map((point) => point.weightGram.toDouble())
        .toList(growable: false);
    final minWeight = weights.reduce((a, b) => a < b ? a : b);
    final maxWeight = weights.reduce((a, b) => a > b ? a : b);
    final range = (maxWeight - minWeight).clamp(50.0, double.infinity);
    final padding = range * 0.2;

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (series.selectedWeeks - 1).toDouble(),
        minY: minWeight - padding,
        maxY: maxWeight + padding,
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
              reservedSize: 48,
              getTitlesWidget: (value, meta) => SideTitleWidget(
                meta: meta,
                child: Text(
                  value.toInt().toString(),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                      ),
                ),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 36,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final weekIndex = value.toInt();
                if (weekIndex < 0 || weekIndex >= series.selectedWeeks) {
                  return const SizedBox.shrink();
                }

                final label = labelBuilder(weekIndex, series.selectedWeeks);
                if (label.isEmpty) {
                  return const SizedBox.shrink();
                }

                return SideTitleWidget(
                  meta: meta,
                  space: 8,
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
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
            spots: series.points
                .map(
                  (point) => FlSpot(
                    point.slotIndex.toDouble(),
                    point.weightGram.toDouble(),
                  ),
                )
                .toList(growable: false),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.primary100.withValues(alpha: 0.45),
            ),
          ),
        ],
      ),
    );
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
                color: selected
                    ? AppColors.textOnDark
                    : AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
