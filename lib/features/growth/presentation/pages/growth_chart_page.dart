import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../application/app_scope.dart';
import '../../../../core/constants/app_icons.dart';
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
  int _selectedDays = 7;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.watch(context);
    final entries = _filteredEntries(controller.entries);

    return AppShellScaffold(
      currentTab: AppTab.growth,
      title: 'Grafik Pertumbuhan',
      subtitle:
          'Pantau tren kenaikan dengan visual yang fokus dan mudah dibaca.',
      body: controller.isLoading && !controller.hasLoaded
          ? const AppLoadingState()
          : controller.hasLoadError && entries.isEmpty
          ? AppEmptyState(
              title: 'Grafik belum siap',
              description:
                  controller.loadErrorMessage ?? 'Data grafik gagal dimuat.',
              actionLabel: 'Coba lagi',
              onAction: controller.retryLoad,
            )
          : entries.isEmpty
          ? AppEmptyState(
              title: 'Belum ada data grafik',
              description:
                  'Tambahkan data timbang untuk mulai membentuk grafik.',
              actionLabel: 'Input Berat Badan',
              onAction: () => controller.setTab(AppTab.weight),
            )
          : Column(
              children: [
                Row(
                  children: [
                    for (final days in const [7, 30, 90]) ...[
                      _RangeChip(
                        label: '$days Hari',
                        selected: _selectedDays == days,
                        onTap: () => setState(() => _selectedDays = days),
                      ),
                      if (days != 90) const SizedBox(width: AppSpacing.sm),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                AppSurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Grafik kenaikan berat badan',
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
                            titlesData: FlTitlesData(
                              rightTitles: const AxisTitles(),
                              topTitles: const AxisTitles(),
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 42,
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
                                  getTitlesWidget: (value, meta) {
                                    final index = value.toInt();
                                    if (index < 0 || index >= entries.length) {
                                      return const SizedBox.shrink();
                                    }
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Text(
                                        DateFormat(
                                          'dd MMM',
                                        ).format(entries[index].measuredAt),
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
                        caption: DateFormat(
                          'dd MMM yyyy',
                        ).format(entries.first.measuredAt),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: AppMetricCard(
                        label: 'BB terakhir',
                        value: '${entries.last.weightGram} gram',
                        caption: DateFormat(
                          'dd MMM yyyy',
                        ).format(entries.last.measuredAt),
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  List<WeightEntry> _filteredEntries(List<WeightEntry> source) {
    if (source.isEmpty) {
      return source;
    }

    final cutoff = DateTime.now().subtract(Duration(days: _selectedDays - 1));
    final filtered = source
        .where(
          (entry) => !entry.measuredAt.isBefore(
            DateTime(cutoff.year, cutoff.month, cutoff.day),
          ),
        )
        .toList();

    return filtered.isEmpty ? source : filtered;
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
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary600 : AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.primary600 : AppColors.border,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: selected
                    ? AppColors.textOnDark
                    : AppColors.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
