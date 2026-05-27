import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../data/models/education_video.dart';
import '../../../../data/repositories/education_repository.dart';
import 'education_category_page.dart';

class EducationListPage extends StatefulWidget {
  const EducationListPage({super.key});

  @override
  State<EducationListPage> createState() => _EducationListPageState();
}

class _EducationListPageState extends State<EducationListPage> {
  final _repo = EducationRepository();
  List<String> _categories = [];
  Map<String, int> _counts = {};
  bool _loading = true;
  String? _error;

  // Keep all videos in memory so we can pass them to EducationCategoryPage
  List<EducationVideo> _videos = [];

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
      final cats = await _repo.getCategories(forceRefresh: force);
      final videos = await _repo.getVideos(forceRefresh: force);
      if (mounted) {
        setState(() {
          _categories = cats;
          _videos = videos;
          _counts = {for (final c in cats) c: videos.where((v) => v.category == c).length};
        });
      }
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

  void _openCategory(String category) {
    final videos = _videos.where((v) => v.category == category).toList();
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => EducationCategoryPage(category: category, videos: videos),
    ));
  }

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

    if (_categories.isEmpty) {
      return ListView(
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
      );
    }

    return RefreshIndicator(
      onRefresh: () => _load(force: true),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        itemCount: _categories.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, i) => _CategoryTile(
          category: _categories[i],
          videoCount: _counts[_categories[i]] ?? 0,
          onTap: () => _openCategory(_categories[i]),
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.videoCount,
    required this.onTap,
  });

  final String category;
  final int videoCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.primary50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.video_library_rounded,
                    size: 22, color: AppColors.primary600),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(category,
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary)),
                    const SizedBox(height: 2),
                    Text('$videoCount video',
                        style: const TextStyle(
                            fontSize: 14, color: AppColors.textMuted)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  size: 20, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
