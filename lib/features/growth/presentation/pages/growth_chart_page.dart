import 'dart:io';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:excel/excel.dart' hide Border, TextSpan;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';

import '../../../../application/app_scope.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/navigation/app_tab.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_loading_state.dart';
import '../../../../core/widgets/app_metric_card.dart';
import '../../../../core/widgets/app_shell_scaffold.dart';
import '../../../../core/widgets/app_surface_card.dart';
import '../../../../services/upload_notification_service.dart';
import '../../../../data/models/weight_entry.dart';

class GrowthChartPage extends StatefulWidget {
  const GrowthChartPage({super.key});

  @override
  State<GrowthChartPage> createState() => _GrowthChartPageState();
}

class _GrowthChartPageState extends State<GrowthChartPage> {
  int? _userSelectedWeekFocus;
  bool _isExporting = false;

  DateTime _startOfDay(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  DateTime _getStartDate(List<WeightEntry> entries) {
    if (entries.isEmpty) return DateTime.now();
    final sorted = [...entries]..sort((a, b) => a.measuredAt.compareTo(b.measuredAt));
    return _startOfDay(sorted.first.measuredAt);
  }

  int _getTotalWeeks(List<WeightEntry> entries) {
    if (entries.isEmpty) return 1;
    final sorted = [...entries]..sort((a, b) => a.measuredAt.compareTo(b.measuredAt));
    final startDate = _startOfDay(sorted.first.measuredAt);
    final latestDate = _startOfDay(sorted.last.measuredAt);
    final diffDays = latestDate.difference(startDate).inDays;
    return (diffDays / 7).floor() + 1;
  }

  int _getDayIndex(WeightEntry entry, DateTime startDate) {
    final diff = _startOfDay(entry.measuredAt).difference(startDate).inDays;
    return diff + 1;
  }

  List<WeightEntry> _getFilteredEntriesForWeek(List<WeightEntry> entries, int weekFocus, DateTime startDate) {
    if (entries.isEmpty) return [];

    final startDay = (weekFocus - 1) * 7 + 1;
    final endDay = weekFocus * 7;

    return entries.where((entry) {
      final dayIndex = _getDayIndex(entry, startDate);
      return dayIndex >= startDay && dayIndex <= endDay;
    }).toList()..sort((a, b) => a.measuredAt.compareTo(b.measuredAt));
  }

  Future<void> _exportExcel() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);

    final controller = AppScope.read(context);
    final baby = controller.baby;
    if (baby == null || controller.entries.isEmpty) {
      setState(() => _isExporting = false);
      return;
    }

    final babyName = baby.name;
    final timestamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final fileName = 'laporan_tumbuh_kembang_${babyName.replaceAll(' ', '_')}_$timestamp.xlsx';

    try {
      final excel = Excel.createExcel();
      final sheet = excel['Riwayat Timbang'];
      excel.delete('Sheet1');

      // Style Header
      final headerStyle = CellStyle(
        bold: true,
        backgroundColorHex: ExcelColor.fromHexString('#2AA699'),
        fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
        horizontalAlign: HorizontalAlign.Center,
      );

      // Header Columns
      final headers = [
        'No',
        'Minggu Ke-',
        'Tanggal',
        'Jam',
        'Berat (gram)',
        'Selisih (g)',
        'Status',
        'Catatan'
      ];
      for (var i = 0; i < headers.length; i++) {
        final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
        cell.value = TextCellValue(headers[i]);
        cell.cellStyle = headerStyle;
      }

      // Format Data (Chronological ASC)
      final history = [...controller.entries]..sort((a, b) => a.measuredAt.compareTo(b.measuredAt));
      final firstDate = history.first.measuredAt;
      final fmtDate = DateFormat('dd/MM/yyyy', 'id');
      final fmtTime = DateFormat('HH:mm', 'id');

      for (var i = 0; i < history.length; i++) {
        final entry = history[i];
        final rowIndex = i + 1;
        final date = entry.measuredAt;
        final weight = entry.weightGram;
        final note = entry.note.isNotEmpty ? entry.note : '-';

        final diffDays = date.difference(firstDate).inDays;
        final weekNum = (diffDays / 7).floor() + 1;

        String trendGram = '-';
        String status = 'Awal';

        if (i > 0) {
          final prevWeight = history[i - 1].weightGram;
          final diff = weight - prevWeight;
          trendGram = (diff > 0 ? '+' : '') + '$diff g';
          if (diff > 0) status = 'Naik';
          else if (diff < 0) status = 'Turun';
          else status = 'Stagnan';
        }

        final values = [
          IntCellValue(rowIndex),
          TextCellValue('Minggu $weekNum'),
          TextCellValue(fmtDate.format(date)),
          TextCellValue(fmtTime.format(date)),
          IntCellValue(weight),
          TextCellValue(trendGram),
          TextCellValue(status),
          TextCellValue(note),
        ];

        for (var j = 0; j < values.length; j++) {
          final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: j, rowIndex: rowIndex));
          cell.value = values[j];
          if (j == 6) {
            if (status == 'Turun') {
              cell.cellStyle = CellStyle(fontColorHex: ExcelColor.fromHexString('#D32F2F'), bold: true);
            } else if (status == 'Naik') {
              cell.cellStyle = CellStyle(fontColorHex: ExcelColor.fromHexString('#2E7D32'), bold: true);
            }
          }
        }
      }

      // Auto-width
      for (var i = 0; i < headers.length; i++) {
        sheet.setColumnWidth(i, i == 7 ? 40 : 15);
      }

      final bytes = excel.encode();
      if (bytes == null) throw Exception('Encode gagal');

      final dir = await getExternalStorageDirectory() ?? await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(bytes);

      if (mounted) {
        UploadNotificationService.instance.showSuccess('Laporan Excel berhasil disimpan.');
        await Future.delayed(const Duration(milliseconds: 1500));
        await OpenFile.open(file.path);
      }
    } catch (e) {
      debugPrint('Export Error: $e');
      if (mounted) {
        UploadNotificationService.instance.showError('Gagal mengekspor data ke Excel.');
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.watch(context);

    final sortedEntries = [...controller.entries]..sort((a, b) => a.measuredAt.compareTo(b.measuredAt));
    final startDate = _getStartDate(sortedEntries);
    final totalWeeks = _getTotalWeeks(sortedEntries);
    final activeWeekFocus = (_userSelectedWeekFocus != null && _userSelectedWeekFocus! <= totalWeeks)
        ? _userSelectedWeekFocus!
        : totalWeeks;

    final entriesInWindow = sortedEntries;
    final focusedWeekEntries = _getFilteredEntriesForWeek(sortedEntries, activeWeekFocus, startDate);
    final hasFocusedEntries = focusedWeekEntries.isNotEmpty;

    int totalGain = 0;
    if (hasFocusedEntries && focusedWeekEntries.length >= 2) {
      totalGain = focusedWeekEntries.last.weightGram - focusedWeekEntries.first.weightGram;
    }

    return AppShellScaffold(
      currentTab: AppTab.growth,
      title: 'Grafik Pertumbuhan',
      subtitle: 'Pantau tren kenaikan mingguan dengan visual yang fokus dan mudah dibaca.',
      showAlertAction: controller.userProfile.role != 'Admin',
      appBarAction: null,
      body: controller.isLoading && !controller.hasLoaded
          ? const AppLoadingState()
          : controller.hasLoadError && controller.entries.isEmpty
          ? AppEmptyState(
              title: 'Data gagal dimuat',
              description: 'Terjadi masalah saat memuat data. Periksa koneksi internet Anda lalu coba lagi.',
              actionLabel: 'Muat Ulang',
              onAction: controller.retryLoad,
            )
          : entriesInWindow.isEmpty
          ? AppEmptyState(
              title: 'Belum ada data timbang',
              description: 'Grafik akan terbentuk setelah Anda mencatat berat badan bayi minimal satu kali.',
              actionLabel: 'Catat Timbang Sekarang',
              onAction: () => controller.setTab(AppTab.weight),
            )
          : Column(
              children: [
                // Week focus tabs (Minggu 1, 2, 3... N)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8EDEB),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        for (int wk = 1; wk <= totalWeeks; wk++)
                          _RangeChip(
                            label: 'Mgg $wk',
                            selected: activeWeekFocus == wk,
                            onTap: () => setState(() => _userSelectedWeekFocus = wk),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Chart Container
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
                        _buildChartSubtitle(focusedWeekEntries, activeWeekFocus, startDate),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SizedBox(
                        height: 220,
                        child: _GrowthLineChart(
                          focusedEntries: focusedWeekEntries,
                          allEntries: entriesInWindow,
                          startDate: startDate,
                          weekFocus: activeWeekFocus,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Focused Week Metrics Card
                if (hasFocusedEntries) ...[
                  Row(
                    children: [
                      Expanded(
                        child: AppMetricCard(
                          label: 'BB awal',
                          value: '${focusedWeekEntries.first.weightGram} gram',
                          caption: _formatDate(focusedWeekEntries.first.measuredAt),
                          badge: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primary100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'H${_getDayIndex(focusedWeekEntries.first, startDate)}',
                              style: const TextStyle(
                                color: AppColors.primary700,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: AppMetricCard(
                          label: 'BB terakhir',
                          value: '${focusedWeekEntries.last.weightGram} gram',
                          caption: _formatDate(focusedWeekEntries.last.measuredAt),
                          badge: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primary100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'H${_getDayIndex(focusedWeekEntries.last, startDate)}',
                              style: const TextStyle(
                                color: AppColors.primary700,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppMetricCard(
                    label: 'Perubahan Berat Badan',
                    valueWidget: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        RichText(
                          text: TextSpan(
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                            children: [
                              TextSpan(
                                text: '${totalGain > 0 ? '+' : ''}$totalGain gram',
                                style: TextStyle(
                                  color: totalGain > 0
                                      ? AppColors.success
                                      : (totalGain < 0
                                          ? AppColors.danger
                                          : AppColors.textPrimary),
                                ),
                              ),
                              TextSpan(
                                text: ' minggu ini',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.normal,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        if (totalGain != 0)
                          Icon(
                            totalGain > 0
                                ? Icons.trending_up_rounded
                                : Icons.trending_down_rounded,
                            size: 32,
                            color: totalGain > 0 ? AppColors.success : AppColors.danger,
                          ),
                      ],
                    ),
                    caption: 'Dihitung dari selisih berat awal dan akhir di Minggu $activeWeekFocus',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _ExportReportCard(
                    onTap: _exportExcel,
                    isExporting: _isExporting,
                  ),
                ] else ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.calendar_today_rounded,
                          color: AppColors.textMuted,
                          size: 46,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Tidak ada data timbang',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Silakan catat berat badan bayi di tab Timbang.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
    );
  }

  String _buildChartSubtitle(List<WeightEntry> entries, int weekFocus, DateTime startDate) {
    final startDay = (weekFocus - 1) * 7 + 1;
    final endDay = weekFocus * 7;
    final weekStart = startDate.add(Duration(days: startDay - 1));
    final weekEnd = startDate.add(Duration(days: endDay - 1));
    final fmtDate = DateFormat('dd MMM yyyy', 'id_ID');
    return '${fmtDate.format(weekStart)} - ${fmtDate.format(weekEnd)}';
  }

  String _formatDate(DateTime value) {
    return DateFormat('dd MMM', 'id_ID').format(value);
  }
}

class _GrowthLineChart extends StatelessWidget {
  const _GrowthLineChart({
    required this.focusedEntries,
    required this.allEntries,
    required this.startDate,
    required this.weekFocus,
  });

  final List<WeightEntry> focusedEntries;
  final List<WeightEntry> allEntries;
  final DateTime startDate;
  final int weekFocus;

  int _getDayIndex(DateTime date) {
    final diff = DateTime(date.year, date.month, date.day)
        .difference(DateTime(startDate.year, startDate.month, startDate.day))
        .inDays;
    return diff + 1;
  }

  double _calculateYInterval(double maxWeight) {
    if (maxWeight <= 1000) return 200;
    if (maxWeight <= 4000) return 500;
    return 1000;
  }

  double _calculateMaxY(double maxWeight) {
    final interval = _calculateYInterval(maxWeight);
    return ((maxWeight / interval).ceil() * interval).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    if (allEntries.isEmpty) return const SizedBox.shrink();

    final weights = allEntries
        .map((point) => point.weightGram.toDouble())
        .toList(growable: false);
    final maxWeight = weights.reduce((a, b) => a > b ? a : b);

    final startDay = (weekFocus - 1) * 7 + 1;
    const minX = 0.0;
    const maxX = 6.0;

    final maxY = _calculateMaxY(maxWeight);
    final yInterval = _calculateYInterval(maxWeight);

    return LineChart(
      LineChartData(
        minX: minX,
        maxX: maxX,
        minY: 0,
        maxY: maxY,
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: true,
          verticalInterval: 1,
          horizontalInterval: yInterval,
          getDrawingVerticalLine: (_) => const FlLine(color: AppColors.border, strokeWidth: 0.5),
          getDrawingHorizontalLine: (_) => const FlLine(color: AppColors.border, strokeWidth: 0.5),
        ),
        titlesData: FlTitlesData(
          rightTitles: const AxisTitles(),
          topTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 48,
              interval: yInterval,
              getTitlesWidget: (value, meta) => Text(
                value.toInt().toString(),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 14),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final xVal = value.toInt();
                if (xVal < 0 || xVal > 6) {
                  return const SizedBox.shrink();
                }

                final day = startDay + xVal;

                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'H$day',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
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
            spots: focusedEntries
                .map(
                  (entry) {
                    final dayIndex = _getDayIndex(entry.measuredAt);
                    final xVal = dayIndex - startDay;
                    return FlSpot(
                      xVal.toDouble(),
                      entry.weightGram.toDouble(),
                    );
                  },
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
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 16),
        margin: const EdgeInsets.symmetric(horizontal: 2),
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
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}

class _ExportReportCard extends StatelessWidget {
  const _ExportReportCard({
    required this.onTap,
    required this.isExporting,
  });

  final VoidCallback onTap;
  final bool isExporting;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isExporting ? null : onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primary100.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: isExporting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation(AppColors.primary600),
                            ),
                          )
                        : const Icon(
                            Icons.description_rounded,
                            color: AppColors.primary600,
                            size: 24,
                          ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cetak Laporan Tumbuh Kembang',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              fontSize: 16,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Unduh riwayat timbang bayi dalam format Excel (.xlsx)',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AppColors.textMuted,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
