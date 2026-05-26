import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../data/models/education_video.dart';
import '../../../../data/repositories/education_repository.dart';
import '../widgets/education_list_widgets.dart';

class EducationListPage extends StatefulWidget {
  const EducationListPage({super.key});

  @override
  State<EducationListPage> createState() => _EducationListPageState();
}

class _EducationListPageState extends State<EducationListPage> {
  final _repo = EducationRepository();
  List<EducationVideo> _videos = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool force = false}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final videos = await _repo.getVideos(forceRefresh: force);
      if (mounted) setState(() => _videos = videos);
    } catch (e) {
      debugPrint('EducationListPage._load error: $e');
      final msg = e.toString().toLowerCase();
      final errorText = msg.contains('permission') || msg.contains('denied')
          ? 'Akses ditolak. Hubungi administrator.'
          : msg.contains('unavailable') || msg.contains('network')
              ? 'Gagal memuat video. Periksa koneksi internet Anda.'
              : 'Gagal memuat video: $e';
      if (mounted) setState(() => _error = errorText);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<EducationVideo> _videosForCategory(String cat) =>
      _videos.where((v) => v.category == cat).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Edukasi Digital'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Muat ulang',
            onPressed: () => _load(force: true),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary50,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.cloud_off_rounded,
                    size: 32, color: AppColors.primary500),
              ),
              const SizedBox(height: 16),
              Text(_error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: AppColors.textSecondary, height: 1.5)),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _load(force: true),
      child: _videos.isEmpty
          ? ListView(
              padding: const EdgeInsets.all(18),
              children: [
                AppEmptyState(
                  title: 'Belum ada konten edukasi',
                  description:
                      'Konten video edukasi belum tersedia saat ini. Silakan cek kembali nanti.',
                  actionLabel: 'Muat Ulang',
                  onAction: () => _load(force: true),
                ),
              ],
            )
          : ListView.builder(
              padding: const EdgeInsets.only(top: 20, bottom: 32),
              itemCount: EducationVideo.categories.length,
              itemBuilder: (_, i) => PlaylistRow(
                category: EducationVideo.categories[i],
                videos: _videosForCategory(EducationVideo.categories[i]),
              ),
            ),
    );
  }
}
