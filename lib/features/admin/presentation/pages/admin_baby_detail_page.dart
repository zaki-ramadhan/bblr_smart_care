import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart' hide Border;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shell_scaffold.dart';
import '../../../../core/widgets/app_surface_card.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/navigation/app_tab.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../services/upload_notification_service.dart';

class AdminBabyDetailPage extends StatefulWidget {
  const AdminBabyDetailPage({
    super.key,
    required this.uid,
    required this.userName,
  });

  final String uid;
  final String userName;

  @override
  State<AdminBabyDetailPage> createState() => _AdminBabyDetailPageState();
}

class _AdminBabyDetailPageState extends State<AdminBabyDetailPage> {
  bool _loading = true;
  Map<String, dynamic>? _babyData;
  Map<String, dynamic>? _userData;
  List<Map<String, dynamic>> _weightEntries = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final babyId = 'baby-${widget.uid}';
      final firestore = FirebaseFirestore.instance;

      final results = await Future.wait([
        firestore.collection('babies').doc(babyId).get(),
        firestore
            .collection('babies')
            .doc(babyId)
            .collection('weight_entries')
            .orderBy('measuredAt', descending: true)
            .get(),
        firestore.collection('users').doc(widget.uid).get(),
      ]);

      final babyDoc = results[0] as DocumentSnapshot<Map<String, dynamic>>;
      final weightSnap = results[1] as QuerySnapshot<Map<String, dynamic>>;
      final userDoc = results[2] as DocumentSnapshot<Map<String, dynamic>>;

      if (mounted) {
        setState(() {
          _babyData = babyDoc.exists ? babyDoc.data() : null;
          _weightEntries = weightSnap.docs.map((d) => d.data()).toList();
          _userData = userDoc.exists ? userDoc.data() : null;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Gagal memuat detail data bayi.';
          _loading = false;
        });
      }
    }
  }

  Future<void> _exportData() async {
    final data = _weightEntries;
    if (data.isEmpty) {
      UploadNotificationService.instance.showError(
        'Tidak ada data untuk diekspor.',
      );
      return;
    }

    final babyName = _babyData?['name'] ?? widget.userName;
    final motherName = _userData?['name'] ?? widget.userName;
    final parity = _userData?['parity'] as String? ?? '-';
    final pregnancyInterval = _userData?['pregnancyInterval'] as String? ?? '-';
    final prematureHistory = _userData?['prematureHistory'] as String? ?? '-';
    final multiplePregnancyHistory =
        _userData?['multiplePregnancyHistory'] as String? ?? '-';

    final timestamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final fileName =
        'riwayat_timbang_${babyName.replaceAll(' ', '_')}_$timestamp.xlsx';

    try {
      final excel = Excel.createExcel();
      final sheet = excel['Riwayat Timbang'];
      excel.delete('Sheet1');

      final titleStyle = CellStyle(
        bold: true,
        fontColorHex: ExcelColor.fromHexString('#1B4D4F'),
        fontSize: 12,
      );

      final labelStyle = CellStyle(
        bold: true,
        backgroundColorHex: ExcelColor.fromHexString('#E8EDEB'),
      );

      // Metadata Header Section
      final metaRows = [
        ['INFORMASI PROFIL IBU & BAYI', ''],
        ['Nama Orang Tua / Ibu', motherName],
        ['Paritas', parity],
        ['Jarak Kehamilan', pregnancyInterval],
        ['Riwayat Prematur', prematureHistory],
        ['Riwayat Kehamilan Ganda', multiplePregnancyHistory],
        ['Nama Bayi', babyName],
      ];

      for (var r = 0; r < metaRows.length; r++) {
        final cellKey = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: r));
        final cellVal = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: r));
        cellKey.value = TextCellValue(metaRows[r][0]);
        cellVal.value = TextCellValue(metaRows[r][1]);
        cellKey.cellStyle = r == 0 ? titleStyle : labelStyle;
      }

      final headerRowIndex = metaRows.length + 1;

      // Style Header Tabel
      final headerStyle = CellStyle(
        bold: true,
        backgroundColorHex: ExcelColor.fromHexString('#2AA699'),
        fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
        horizontalAlign: HorizontalAlign.Center,
      );

      // Header Kolom
      final headers = [
        'No',
        'Minggu Ke-',
        'Tanggal',
        'Jam',
        'Berat (gram)',
        'Selisih (g)',
        'Tren (%)',
        'Status',
        'Catatan',
        'Paritas Ibu',
        'Jarak Kehamilan',
        'Riwayat Prematur',
        'Kehamilan Ganda',
      ];
      for (var i = 0; i < headers.length; i++) {
        final cell = sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: i, rowIndex: headerRowIndex),
        );
        cell.value = TextCellValue(headers[i]);
        cell.cellStyle = headerStyle;
      }

      // Format Data (Kronologis ASC)
      final history = data.reversed.toList();
      final firstDate = (history.first['measuredAt'] as Timestamp?)?.toDate() ??
          DateTime.now();
      final fmtDate = DateFormat('dd/MM/yyyy', 'id');
      final fmtTime = DateFormat('HH:mm', 'id');

      for (var i = 0; i < history.length; i++) {
        final entry = history[i];
        final rowIndex = headerRowIndex + 1 + i;
        final date = (entry['measuredAt'] as Timestamp?)?.toDate() ??
            DateTime.now();
        final weight = entry['weightGram'] ?? 0;
        final note = entry['note'] as String? ?? '-';

        final diffDays = date.difference(firstDate).inDays;
        final weekNum = (diffDays / 7).floor() + 1;

        String trendGram = '-';
        String trendPct = '-';
        String status = 'Awal';

        if (i > 0) {
          final prevWeight = history[i - 1]['weightGram'] ?? 0;
          final diff = weight - prevWeight;
          trendGram = (diff > 0 ? '+' : '') + '$diff g';
          if (prevWeight > 0) {
            final pct = (diff / prevWeight) * 100;
            trendPct = (diff > 0 ? '+' : '') + '${pct.toStringAsFixed(1)}%';
          }
          if (diff > 0) {
            status = 'Naik';
          } else if (diff < 0) {
            status = 'Turun';
          } else {
            status = 'Stagnan';
          }
        }

        final values = [
          IntCellValue(i + 1),
          TextCellValue('Minggu $weekNum'),
          TextCellValue(fmtDate.format(date)),
          TextCellValue(fmtTime.format(date)),
          IntCellValue(weight),
          TextCellValue(trendGram),
          TextCellValue(trendPct),
          TextCellValue(status),
          TextCellValue(note),
          TextCellValue(parity),
          TextCellValue(pregnancyInterval),
          TextCellValue(prematureHistory),
          TextCellValue(multiplePregnancyHistory),
        ];

        for (var j = 0; j < values.length; j++) {
          final cell = sheet.cell(
            CellIndex.indexByColumnRow(columnIndex: j, rowIndex: rowIndex),
          );
          cell.value = values[j];
          if (j == 7) {
            if (status == 'Turun') {
              cell.cellStyle = CellStyle(
                fontColorHex: ExcelColor.fromHexString('#D32F2F'),
                bold: true,
              );
            } else if (status == 'Naik') {
              cell.cellStyle = CellStyle(
                fontColorHex: ExcelColor.fromHexString('#2E7D32'),
                bold: true,
              );
            }
          }
        }
      }

      // Auto-width
      for (var i = 0; i < headers.length; i++) {
        sheet.setColumnWidth(i, (i == 8 || i >= 9) ? 25 : 15);
      }

      final bytes = excel.encode();
      if (bytes == null) throw Exception('Encode gagal');

      final dir = await getExternalStorageDirectory() ?? await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(bytes);

      // Notifikasi via Overlay (100% Aman dari debugLocked)
      UploadNotificationService.instance.showSuccess('File disimpan: $fileName');

      // Jeda 2 detik agar notifikasi terbaca jelas sebelum pindah aplikasi
      await Future.delayed(const Duration(milliseconds: 2000));
      await OpenFile.open(file.path);
    } catch (e) {
      debugPrint('Export Error: $e');
      UploadNotificationService.instance.showError('Gagal membuat file Excel. Coba lagi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppShellScaffold(
      currentTab: AppTab.home,
      title: 'Detail Bayi',
      subtitle: 'Memantau data tumbuh kembang dari ${widget.userName}.',
      showAlertAction: false,
      appBarAction: IconButton(
        icon: const Icon(Icons.file_download_outlined),
        onPressed: _exportData,
        tooltip: 'Export Excel',
      ),
      body: _loading
          ? const Center(heightFactor: 5, child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    children: [
                      const SizedBox(height: 40),
                      const Icon(Icons.error_outline_rounded, size: 48, color: AppColors.danger),
                      const SizedBox(height: 16),
                      Text(_error!, style: const TextStyle(color: AppColors.textSecondary)),
                      TextButton(onPressed: _loadData, child: const Text('Coba Lagi')),
                    ],
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBabyInfoCard(),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Riwayat Berat Badan', style: Theme.of(context).textTheme.titleMedium),
                        Text('${_weightEntries.length} Data', style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _weightEntries.isEmpty ? _buildEmptyState() : _buildHistoryList(),
                  ],
                ),
    );
  }

  Widget _buildBabyInfoCard() {
    if (_babyData == null) {
      return AppSurfaceCard(
        child: Row(
          children: [
            const Icon(Icons.child_care_rounded, color: AppColors.textMuted, size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                'Bunda belum mengisi data profil bayi.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Kalkulasi Usia Dinamis
    final int initialAge = _babyData!['ageDays'] ?? 0;
    final Timestamp? updatedAtTs = _babyData!['updatedAt'] as Timestamp?;
    int currentAge = initialAge;
    
    if (updatedAtTs != null) {
      final lastUpdate = updatedAtTs.toDate();
      final diffDays = DateTime.now().difference(lastUpdate).inDays;
      currentAge = initialAge + diffDays;
    }

    final targetMin = _babyData!['targetMinGainGram'];
    final targetMax = _babyData!['targetMaxGainGram'];
    final targetLabel = (targetMin != null && targetMax != null)
        ? '$targetMin–$targetMax g/minggu'
        : '-';

    return AppSurfaceCard(
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.child_care_rounded, color: AppColors.primary600),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _babyData!['name'] ?? 'Tanpa Nama',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Target: $targetLabel',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary100,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _babyData!['categoryLabel'] ?? 'BBLR',
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary700),
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _infoItem('Usia', '$currentAge Hari'),
              _infoItem('Data Timbang', '${_weightEntries.length} Kali'),
              _infoItem('Terbaru', _weightEntries.isEmpty ? '-' : '${_weightEntries.first['weightGram'] ?? '-'}g'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary700)),
      ],
    );
  }

  Widget _buildHistoryList() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _weightEntries.length,
        separatorBuilder: (_, __) => const Divider(height: 1, indent: 56),
        itemBuilder: (context, index) {
          final entry = _weightEntries[index];
          final date = (entry['measuredAt'] as Timestamp?)?.toDate() ?? DateTime.now();
          final weight = entry['weightGram'] ?? 0;
          final note = entry['note'] as String? ?? '';

          // Hitung tren dibanding data sebelumnya (indeks+1 karena sorting DESC)
          Widget? trailingWidget;
          if (index < _weightEntries.length - 1) {
            final prevWeight = _weightEntries[index + 1]['weightGram'] ?? 0;
            final diff = weight - prevWeight;
            if (diff != 0) {
              final color = diff > 0 ? AppColors.success : AppColors.danger;
              final icon = diff > 0 ? Icons.trending_up_rounded : Icons.trending_down_rounded;
              final label = (diff > 0 ? '+' : '') + '$diff g';

              trailingWidget = Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                  const SizedBox(width: 4),
                  Icon(icon, color: color, size: 18),
                ],
              );
            }
          }

          return ListTile(
            leading: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(DateFormat('dd').format(date), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text(DateFormat('MMM').format(date), style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
              ],
            ),
            title: Text('$weight gram', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: note.isNotEmpty 
              ? Text(note, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12))
              : Text(DateFormat('HH:mm').format(date), style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
            trailing: trailingWidget,
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return AppEmptyState(
      title: 'Belum Ada Riwayat Timbang',
      description: 'Bunda belum pernah melakukan pencatatan berat badan bayi di aplikasi ini.',
    );
  }
}
