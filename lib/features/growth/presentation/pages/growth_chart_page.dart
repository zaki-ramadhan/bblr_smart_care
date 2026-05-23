import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../application/app_scope.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/navigation/app_tab.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_metric_card.dart';
import '../../../../core/widgets/app_shell_scaffold.dart';
import '../../../../core/widgets/app_surface_card.dart';

class GrowthChartPage extends StatelessWidget {
  const GrowthChartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.watch(context);
    final entries = controller.entries;

    return AppShellScaffold(
      currentTab: AppTab.growth,
      title: 'Grafik Pertumbuhan',
      subtitle:
          'Pantau tren kenaikan dengan visual yang fokus dan mudah dibaca.',
      body: entries.isEmpty
          ? const AppEmptyState(
              title: 'Belum ada data grafik',
              description:
                  'Tambahkan data timbang untuk mulai membentuk grafik.',
            )
          : Column(
              children: [
                AppSurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Grafik kenaikan',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SizedBox(
                        height: 220,
                        child: LineChart(
                          LineChartData(
                            minX: 0,
                            maxX: (entries.length - 1).toDouble(),
                            minY: (entries.first.weightGram - 80).toDouble(),
                            maxY: (entries.last.weightGram + 80).toDouble(),
                            borderData: FlBorderData(show: false),
                            gridData: FlGridData(
                              drawVerticalLine: false,
                              getDrawingHorizontalLine: (_) =>
                                  const FlLine(color: AppColors.border),
                            ),
                            titlesData: const FlTitlesData(
                              rightTitles: AxisTitles(),
                              topTitles: AxisTitles(),
                            ),
                            lineBarsData: [
                              LineChartBarData(
                                isCurved: true,
                                color: AppColors.chartPrimary,
                                barWidth: 4,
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
                        value: '${entries.first.weightGram} gram',
                        caption: 'Awal pemantauan',
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: AppMetricCard(
                        label: 'BB terbaru',
                        value: '${entries.last.weightGram} gram',
                        caption: 'Data terakhir',
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}
