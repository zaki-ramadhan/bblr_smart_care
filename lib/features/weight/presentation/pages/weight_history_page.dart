import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../application/app_scope.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_surface_card.dart';
import '../../../../data/models/weight_entry.dart';
import '../widgets/edit_weight_bottom_sheet.dart';

class WeightHistoryPage extends StatefulWidget {
  const WeightHistoryPage({super.key});

  @override
  State<WeightHistoryPage> createState() => _WeightHistoryPageState();
}

class _WeightHistoryPageState extends State<WeightHistoryPage> {
  DateTime? _filterDate;

  List<WeightEntry> _filtered(List<WeightEntry> all) {
    if (_filterDate == null) return all;
    return all.where((e) {
      final d = e.measuredAt;
      return d.year == _filterDate!.year &&
          d.month == _filterDate!.month &&
          d.day == _filterDate!.day;
    }).toList();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _filterDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035, 12, 31),
    );
    if (picked != null) setState(() => _filterDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    final all = AppScope.watch(context).entries.reversed.toList();
    final entries = _filtered(all);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Semua Riwayat Timbang'),
        actions: [
          if (_filterDate != null)
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: 'Hapus filter',
              onPressed: () => setState(() => _filterDate = null),
            ),
          IconButton(
            icon: const Icon(Icons.calendar_month_outlined),
            tooltip: 'Filter tanggal',
            onPressed: _pickDate,
          ),
        ],
      ),
      body: Column(
        children: [
          if (_filterDate != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
              child: Row(
                children: [
                  const Icon(Icons.filter_alt_outlined, size: 16, color: AppColors.primary600),
                  const SizedBox(width: 6),
                  Text(
                    'Menampilkan: ${DateFormat('dd MMM yyyy').format(_filterDate!)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.primary600,
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: entries.isEmpty
                ? Center(
                    child: Text(
                      _filterDate != null
                          ? 'Tidak ada data pada tanggal ini.'
                          : 'Belum ada data timbang.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(18),
                    itemCount: entries.length,
                    separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      final formattedDate =
                          DateFormat('dd MMM yyyy, HH:mm').format(entry.measuredAt);
                      return GestureDetector(
                        onTap: () => EditWeightBottomSheet.show(context, entry),
                        child: AppSurfaceCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${entry.weightGram} gram',
                                      style: Theme.of(context).textTheme.titleLarge,
                                    ),
                                  ),
                                  const Icon(
                                    Icons.edit_outlined,
                                    size: 18,
                                    color: AppColors.primary600,
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(formattedDate, style: Theme.of(context).textTheme.bodySmall),
                              if (entry.note.isNotEmpty) ...[
                                const SizedBox(height: AppSpacing.sm),
                                Text(entry.note, style: Theme.of(context).textTheme.bodySmall),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
