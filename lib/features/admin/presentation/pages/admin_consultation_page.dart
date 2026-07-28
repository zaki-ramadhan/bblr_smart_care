import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart' hide Border;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../data/models/consultation_report.dart';
import '../../../../data/repositories/consultation_repository.dart';
import '../../../../services/cloudinary_cache_manager.dart';
import '../../../../services/upload_notification_service.dart';

class AdminConsultationPage extends StatefulWidget {
  const AdminConsultationPage({super.key});

  @override
  State<AdminConsultationPage> createState() => _AdminConsultationPageState();
}

class _AdminConsultationPageState extends State<AdminConsultationPage> {
  final _repo = ConsultationRepository();
  final _searchCtrl = TextEditingController();
  List<ConsultationReport> _all = [];
  bool _loading = true;
  bool _isNavigating = false;

  // Filters
  String? _filterUser;
  DateTime? _filterDateFrom;
  DateTime? _filterDateTo;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _load();
    _searchCtrl.addListener(
      () =>
          setState(() => _searchQuery = _searchCtrl.text.trim().toLowerCase()),
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load({bool force = false}) async {
    setState(() => _loading = true);
    try {
      final data = await _repo.getAll(forceRefresh: force);
      if (mounted) setState(() => _all = data);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<ConsultationReport> get _filtered {
    return _all.where((r) {
      if (_filterUser != null && r.userId != _filterUser) return false;
      if (_filterDateFrom != null && r.consultDate.isBefore(_filterDateFrom!))
        return false;
      if (_filterDateTo != null &&
          r.consultDate.isAfter(_filterDateTo!.add(const Duration(days: 1))))
        return false;
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery;
        if (!r.userName.toLowerCase().contains(q) &&
            !r.babyName.toLowerCase().contains(q))
          return false;
      }
      return true;
    }).toList();
  }

  List<String> get _userOptions {
    final seen = <String>{};
    return _all.where((r) => seen.add(r.userId)).map((r) => r.userId).toList();
  }

  String _userLabel(String userId) {
    final r = _all.firstWhere(
      (r) => r.userId == userId,
      orElse: () => _all.first,
    );
    return r.userName;
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: (_filterDateFrom != null && _filterDateTo != null)
          ? DateTimeRange(start: _filterDateFrom!, end: _filterDateTo!)
          : null,
      helpText: 'Pilih Rentang Tanggal',
      saveText: 'Terapkan',
    );
    if (picked != null) {
      setState(() {
        _filterDateFrom = picked.start;
        _filterDateTo = picked.end;
      });
    }
  }

  void _clearFilters() {
    _searchCtrl.clear();
    setState(() {
      _filterUser = null;
      _filterDateFrom = null;
      _filterDateTo = null;
      _searchQuery = '';
    });
  }

  Future<void> _exportExcel() async {
    final data = _filtered;
    if (data.isEmpty) {
      UploadNotificationService.instance.showError(
        'Tidak ada data untuk diekspor.',
      );
      return;
    }

    try {
      final excel = Excel.createExcel();
      final sheet = excel['Laporan Konsultasi'];
      excel.delete('Sheet1');

      final userIds = data.map((d) => d.userId).toSet();
      final userMap = <String, Map<String, dynamic>>{};
      for (final uid in userIds) {
        try {
          final doc = await FirebaseFirestore.instance
              .collection('users')
              .doc(uid)
              .get();
          if (doc.exists && doc.data() != null) {
            userMap[uid] = doc.data()!;
          }
        } catch (_) {}
      }

      // Header
      final headers = [
        'No',
        'Nama Orang Tua',
        'Nama Bayi',
        'Tanggal Konsultasi',
        'Topik',
        'Catatan',
        'Paritas Ibu',
        'Jarak Kehamilan',
        'Riwayat Prematur',
        'Kehamilan Ganda',
        'Jumlah Foto',
        'URL Foto 1',
        'URL Foto 2',
        'URL Foto 3',
        'Dibuat Pada',
      ];
      for (var i = 0; i < headers.length; i++) {
        final cell = sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0),
        );
        cell.value = TextCellValue(headers[i]);
        cell.cellStyle = CellStyle(
          bold: true,
          backgroundColorHex: ExcelColor.fromHexString('#2AA699'),
          fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
        );
      }

      // Rows
      final fmt = DateFormat('dd/MM/yyyy', 'id');
      final fmtFull = DateFormat('dd/MM/yyyy HH:mm', 'id');
      String str(String? s) => (s == null || s.trim().isEmpty) ? '-' : s;

      for (var i = 0; i < data.length; i++) {
        final r = data[i];
        final row = i + 1;
        final u = userMap[r.userId];

        final values = [
          IntCellValue(row),
          TextCellValue(str(r.userName)),
          TextCellValue(str(r.babyName)),
          TextCellValue(fmt.format(r.consultDate)),
          TextCellValue(str(r.topic)),
          TextCellValue(str(r.notes)),
          TextCellValue(str(u?['parity'] as String?)),
          TextCellValue(str(u?['pregnancyInterval'] as String?)),
          TextCellValue(str(u?['prematureHistory'] as String?)),
          TextCellValue(str(u?['multiplePregnancyHistory'] as String?)),
          IntCellValue(r.photoUrls.length),
          TextCellValue(r.photoUrls.isNotEmpty ? r.photoUrls[0] : '-'),
          TextCellValue(r.photoUrls.length > 1 ? r.photoUrls[1] : '-'),
          TextCellValue(r.photoUrls.length > 2 ? r.photoUrls[2] : '-'),
          TextCellValue(fmtFull.format(r.createdAt)),
        ];
        for (var j = 0; j < values.length; j++) {
          sheet
                  .cell(
                    CellIndex.indexByColumnRow(columnIndex: j, rowIndex: row),
                  )
                  .value =
              values[j];
        }
      }

      // Auto-width approximation
      for (var i = 0; i < headers.length; i++) {
        sheet.setColumnWidth(i, i < 4 ? 20 : (i < 10 ? 25 : 15));
      }

      final bytes = excel.encode();
      if (bytes == null) throw Exception('Encode gagal');

      final dir =
          await getExternalStorageDirectory() ??
          await getApplicationDocumentsDirectory();
      final timestamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
      final file = File('${dir.path}/laporan_konsultasi_$timestamp.xlsx');
      await file.writeAsBytes(bytes);

      // Notifikasi via Overlay (100% Aman dari debugLocked)
      UploadNotificationService.instance.showSuccess(
        'File disimpan: laporan_konsultasi_$timestamp.xlsx',
      );

      // Jeda 2 detik agar notifikasi terbaca jelas sebelum pindah aplikasi
      await Future.delayed(const Duration(milliseconds: 2000));
      await OpenFile.open(file.path);
    } catch (e) {
      UploadNotificationService.instance.showError(
        'Gagal membuat file Excel. Coba lagi.',
      );
    }
  }

  void _openDetail(ConsultationReport report) {
    if (_isNavigating) return;
    _isNavigating = true;
    Navigator.of(context)
        .push(
      MaterialPageRoute(
        builder: (_) => _ConsultationDetailPage(report: report),
      ),
    )
        .then((_) {
      if (mounted) setState(() => _isNavigating = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    final hasFilter =
        _filterUser != null ||
        _filterDateFrom != null ||
        _filterDateTo != null ||
        _searchQuery.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Laporan Konsultasi'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download_outlined),
            tooltip: 'Export Excel',
            onPressed: _exportExcel,
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => _load(force: true),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search field
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Cari nama orang tua atau bayi...',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () => _searchCtrl.clear(),
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                isDense: true,
              ),
            ),
          ),
          // Chip filters
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
            child: _FilterBar(
              userOptions: _userOptions,
              selectedUser: _filterUser,
              dateFrom: _filterDateFrom,
              dateTo: _filterDateTo,
              userLabel: _userLabel,
              onUserChanged: (v) => setState(() => _filterUser = v),
              onPickDateRange: _pickDateRange,
              onClear: hasFilter ? _clearFilters : null,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text(
              '${filtered.length} laporan ditemukan',
              style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
            ),
          ),
          if (_loading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (filtered.isEmpty)
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  AppEmptyState(
                    title: 'Belum ada laporan',
                    description: hasFilter
                        ? 'Tidak ada laporan yang sesuai filter.'
                        : 'Belum ada laporan konsultasi.',
                    actionLabel: hasFilter ? 'Hapus Filter' : null,
                    onAction: hasFilter ? _clearFilters : null,
                  ),
                ],
              ),
            )
          else
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => _load(force: true),
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => _AdminReportCard(
                    report: filtered[i],
                    onTap: () => _openDetail(filtered[i]),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Filter Bar ───────────────────────────────────────────────────────────────

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.userOptions,
    required this.selectedUser,
    required this.dateFrom,
    required this.dateTo,
    required this.userLabel,
    required this.onUserChanged,
    required this.onPickDateRange,
    this.onClear,
  });

  final List<String> userOptions;
  final String? selectedUser;
  final DateTime? dateFrom;
  final DateTime? dateTo;
  final String Function(String) userLabel;
  final ValueChanged<String?> onUserChanged;
  final VoidCallback onPickDateRange;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd/MM/yy', 'id');
    final dateActive = dateFrom != null || dateTo != null;
    final dateLabel = dateActive
        ? '${dateFrom != null ? fmt.format(dateFrom!) : '?'}  –  ${dateTo != null ? fmt.format(dateTo!) : '?'}'
        : 'Rentang Tanggal';

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _FilterChip(
            label: selectedUser != null
                ? userLabel(selectedUser!)
                : 'Semua Pengguna',
            active: selectedUser != null,
            icon: Icons.person_outline_rounded,
            onTap: () => showModalBottomSheet<void>(
              context: context,
              backgroundColor: AppColors.surface,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              builder: (sheetCtx) => _UserPickerSheet(
                options: userOptions,
                selected: selectedUser,
                userLabel: userLabel,
                onSelected: (v) {
                  Navigator.pop(sheetCtx);
                  onUserChanged(v);
                },
              ),
            ),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: dateLabel,
            active: dateActive,
            icon: Icons.date_range_rounded,
            onTap: onPickDateRange,
          ),
          if (onClear != null) ...[
            const SizedBox(width: 8),
            _FilterChip(
              label: 'Reset',
              active: false,
              icon: Icons.close_rounded,
              onTap: onClear!,
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.active,
    required this.icon,
    required this.onTap,
  });
  final String label;
  final bool active;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: active ? AppColors.primary100 : AppColors.surface,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: active ? AppColors.primary500 : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: active ? AppColors.primary600 : AppColors.textMuted,
            ),
            const SizedBox(width: 7),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: active ? AppColors.primary700 : AppColors.textSecondary,
                fontWeight: active ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UserPickerSheet extends StatelessWidget {
  const _UserPickerSheet({
    required this.options,
    required this.selected,
    required this.userLabel,
    required this.onSelected,
  });
  final List<String> options;
  final String? selected;
  final String Function(String) userLabel;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(
              Icons.people_outline_rounded,
              color: AppColors.primary600,
            ),
            title: const Text('Semua Pengguna'),
            selected: selected == null,
            onTap: () => onSelected(null),
          ),
          ...options.map(
            (uid) => ListTile(
              leading: const Icon(
                Icons.person_outline_rounded,
                color: AppColors.primary600,
              ),
              title: Text(userLabel(uid)),
              selected: selected == uid,
              onTap: () => onSelected(uid),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}


// ── Avatar Helpers ──────────────────────────────────────────────────────────

Color _getAvatarColor(String name) {
  const colors = [
    AppColors.primary500,
    AppColors.info,
    AppColors.success,
    AppColors.warning,
    AppColors.tertiary500,
  ];
  if (name.isEmpty) return AppColors.primary500;
  return colors[name.codeUnitAt(0) % colors.length];
}

Widget _buildAvatar(String name, {double size = 36}) {
  final color = _getAvatarColor(name);
  return Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Center(
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.45,
        ),
      ),
    ),
  );
}

// ── Report Card (admin list) ─────────────────────────────────────────────────

class _AdminReportCard extends StatelessWidget {
  const _AdminReportCard({required this.report, required this.onTap});
  final ConsultationReport report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _buildAvatar(report.userName),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          report.userName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Bayi: ${report.babyName}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    DateFormat('dd MMM yyyy', 'id').format(report.consultDate),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                report.topic,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.textPrimary),
              ),
              if (report.photoUrls.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.photo_outlined,
                      size: 14,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${report.photoUrls.length} foto',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const Spacer(),
                    const Text(
                      'Lihat detail →',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.primary600,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ── Detail Page ──────────────────────────────────────────────────────────────

class _ConsultationDetailPage extends StatelessWidget {
  const _ConsultationDetailPage({required this.report});
  final ConsultationReport report;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detail Laporan'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _DetailCard(
            children: [
              _DetailRow('Nama Orang Tua', report.userName),
              const Divider(height: 20),
              _DetailRow('Nama Bayi', report.babyName),
              const Divider(height: 20),
              _DetailRow(
                'Tanggal Konsultasi',
                DateFormat('dd MMMM yyyy', 'id').format(report.consultDate),
              ),
              const Divider(height: 20),
              _DetailRow(
                'Dibuat',
                DateFormat('dd MMM yyyy, HH:mm', 'id').format(report.createdAt),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _DetailCard(
            children: [
              const Text(
                'Topik / Keluhan',
                style: TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
              const SizedBox(height: 6),
              Text(
                report.topic,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          if (report.notes.isNotEmpty) ...[
            const SizedBox(height: 14),
            _DetailCard(
              children: [
                const Text(
                  'Catatan Hasil',
                  style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                ),
                const SizedBox(height: 6),
                Text(
                  report.notes,
                  style: const TextStyle(color: AppColors.textPrimary),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          Text(
            'Bukti Konsultasi / Screenshot',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          if (report.photoUrls.isEmpty)
            _DetailCard(
              children: [
                Center(
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      Image.asset(
                        'assets/img/empty-state-ui.png',
                        height: 100,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Tidak ada bukti foto yang dilampirkan',
                        style:
                            TextStyle(color: AppColors.textMuted, fontSize: 13),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ],
            )
          else
            ...report.photoUrls.map(
              (url) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GestureDetector(
                  onTap: () => _openPhoto(context, url),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CachedNetworkImage(
                      imageUrl: url,
                      cacheManager: CloudinaryCacheManager.instance,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        height: 200,
                        color: AppColors.primary50,
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                      errorWidget: (_, __, ___) => Container(
                        height: 200,
                        color: AppColors.border,
                        child: const Icon(
                          Icons.broken_image_outlined,
                          color: AppColors.textMuted,
                          size: 40,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _openPhoto(BuildContext context, String url) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
          ),
          body: Center(
            child: InteractiveViewer(
              child: CachedNetworkImage(
                imageUrl: url,
                cacheManager: CloudinaryCacheManager.instance,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
