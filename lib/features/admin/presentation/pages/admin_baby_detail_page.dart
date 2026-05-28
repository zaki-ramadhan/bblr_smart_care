import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shell_scaffold.dart';
import '../../../../core/widgets/app_surface_card.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/navigation/app_tab.dart';
import '../../../../core/widgets/app_empty_state.dart';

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
        firestore.collection('babies').doc(babyId).collection('weight_entries').orderBy('measuredAt', descending: true).get(),
      ]);

      final babyDoc = results[0] as DocumentSnapshot<Map<String, dynamic>>;
      final weightSnap = results[1] as QuerySnapshot<Map<String, dynamic>>;

      if (mounted) {
        setState(() {
          _babyData = babyDoc.exists ? babyDoc.data() : null;
          _weightEntries = weightSnap.docs.map((d) => d.data()).toList();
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
    if (_weightEntries.isEmpty) {
      AppFeedback.showError(context, 'Tidak ada data untuk diekspor.');
      return;
    }

    try {
      // Simulasi pembuatan CSV
      final header = 'Tanggal,Berat(gram),Catatan\n';
      final rows = _weightEntries.map((e) {
        final date = (e['measuredAt'] as Timestamp?)?.toDate() ?? DateTime.now();
        final weight = e['weightGram'] ?? 0;
        final note = (e['note'] as String? ?? '').replaceAll(',', ';');
        return '${DateFormat('dd/MM/yyyy HH:mm').format(date)},$weight,$note';
      }).join('\n');

      final csv = header + rows;
      
      // Di dunia nyata, kita akan menggunakan path_provider dan share_plus
      // Untuk demo, kita beri feedback sukses
      debugPrint('Generated CSV Content:\n$csv');
      
      if (mounted) {
        AppFeedback.showSuccess(context, 'Data berhasil disiapkan untuk ekspor (CSV).');
      }
    } catch (e) {
      if (mounted) {
        AppFeedback.showError(context, 'Gagal mengekspor data.');
      }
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
        icon: const Icon(Icons.download_rounded),
        onPressed: _exportData,
        tooltip: 'Ekspor Data CSV',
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
