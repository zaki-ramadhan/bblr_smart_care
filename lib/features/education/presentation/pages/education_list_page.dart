import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/education_video.dart';
import '../../../../data/repositories/education_repository.dart';
import 'education_detail_page.dart';

// Category icon mapping
const _categoryIcons = <String, IconData>{
  'Pemberian ASI': Icons.water_drop_rounded,
  'Kangaroo Mother Care (KMC)': Icons.favorite_rounded,
  'Tanda Bahaya Bayi': Icons.warning_amber_rounded,
  'Jadwal Kontrol Rutin': Icons.calendar_month_rounded,
  'Perawatan di Rumah': Icons.home_rounded,
  'Monitoring Berat Badan': Icons.monitor_weight_rounded,
  'Menjaga Suhu Tubuh': Icons.thermostat_rounded,
  'Pemantauan Kondisi Bayi': Icons.health_and_safety_rounded,
};

class EducationListPage extends StatefulWidget {
  const EducationListPage({super.key});

  @override
  State<EducationListPage> createState() => _EducationListPageState();
}

class _EducationListPageState extends State<EducationListPage> {
  final _repo = EducationRepository();
  List<EducationVideo> _videos = [];
  String? _selectedCategory;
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

  List<EducationVideo> get _filtered => _selectedCategory == null
      ? _videos
      : _videos.where((v) => v.category == _selectedCategory).toList();

  int _countForCategory(String cat) =>
      _videos.where((v) => v.category == cat).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (_, _) => [
          SliverAppBar(
            expandedHeight: 130,
            floating: false,
            pinned: true,
            backgroundColor: AppColors.primary700,
            foregroundColor: Colors.white,
            elevation: 0,
            leading: _selectedCategory != null
                ? IconButton(
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: () => setState(() => _selectedCategory = null),
                  )
                : null,
            title: Text(
              _selectedCategory ?? 'Edukasi Digital',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh_rounded),
                tooltip: 'Muat ulang',
                onPressed: () => _load(force: true),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary900, AppColors.primary600],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 0, 16),
                    child: Text(
                      _selectedCategory != null
                          ? '${_filtered.length} video ditemukan'
                          : '${_videos.length} video tersedia · ${EducationVideo.categories.length} kategori',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.75),
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
        body: _buildBody(),
      ),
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
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.cloud_off_rounded,
                    size: 36, color: AppColors.danger),
              ),
              const SizedBox(height: 16),
              Text(_error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 14, height: 1.5)),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Coba Lagi'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary600,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // No category selected → show 2-column category grid
    if (_selectedCategory == null) {
      return RefreshIndicator(
        onRefresh: () => _load(force: true),
        child: GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.35,
          ),
          itemCount: EducationVideo.categories.length,
          itemBuilder: (_, i) {
            final cat = EducationVideo.categories[i];
            return _CategoryCard(
              label: cat,
              icon: _categoryIcons[cat] ?? Icons.play_lesson_rounded,
              count: _countForCategory(cat),
              onTap: () => setState(() => _selectedCategory = cat),
            );
          },
        ),
      );
    }

    // Category selected → show video list
    final list = _filtered;
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: AppColors.primary50,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.video_library_outlined,
                  size: 40, color: AppColors.primary500),
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum ada video untuk\nkategori ini.',
              style: TextStyle(
                  color: AppColors.textSecondary, fontSize: 14, height: 1.5),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _load(force: true),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        itemCount: list.length,
        itemBuilder: (_, i) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _VideoCard(
            video: list[i],
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                  builder: (_) => EducationDetailPage(video: list[i])),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Category card (2-col grid) ────────────────────────────────────────────────

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.label,
    required this.icon,
    required this.count,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary600, AppColors.primary500],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 22, color: Colors.white),
              ),
              const Spacer(),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text(
                    '$count video',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      color: AppColors.primary600,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  const Icon(Icons.chevron_right_rounded,
                      size: 16, color: AppColors.textMuted),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Video card ────────────────────────────────────────────────────────────────

class _VideoCard extends StatelessWidget {
  const _VideoCard({required this.video, required this.onTap});

  final EducationVideo video;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  height: 160,
                  width: double.infinity,
                  color: AppColors.primary100,
                  child: video.thumbnailUrl.isNotEmpty
                      ? Image.network(video.thumbnailUrl, fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const _ThumbnailPlaceholder())
                      : const _ThumbnailPlaceholder(),
                ),
                Positioned.fill(
                  child: Center(
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.45),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.play_arrow_rounded,
                          color: Colors.white, size: 32),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    video.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: AppColors.textPrimary),
                  ),
                  if (video.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      video.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.textMuted, height: 1.4),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.play_circle_outline_rounded,
                          size: 15, color: AppColors.primary500),
                      const SizedBox(width: 4),
                      const Text(
                        'Tonton video',
                        style: TextStyle(
                            fontSize: 12,
                            color: AppColors.primary600,
                            fontWeight: FontWeight.w600),
                      ),
                      const Spacer(),
                      const Icon(Icons.arrow_forward_rounded,
                          size: 15, color: AppColors.primary500),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThumbnailPlaceholder extends StatelessWidget {
  const _ThumbnailPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(Icons.video_library_rounded,
          size: 48, color: AppColors.primary500),
    );
  }
}
