import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/education_video.dart';
import '../../../../data/repositories/education_repository.dart';
import 'education_category_page.dart';
import 'education_detail_page.dart';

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
                      color: AppColors.textSecondary,
                      fontSize: 15,
                      height: 1.5)),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Coba Lagi'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary600,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 12),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _load(force: true),
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 20, bottom: 32),
        itemCount: EducationVideo.categories.length,
        itemBuilder: (_, i) => _PlaylistRow(
          category: EducationVideo.categories[i],
          videos: _videosForCategory(EducationVideo.categories[i]),
          onTap: (v) => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => EducationDetailPage(video: v)),
          ),
        ),
      ),
    );
  }
}


class _PlaylistRow extends StatelessWidget {
  const _PlaylistRow({
    required this.category,
    required this.videos,
    required this.onTap,
  });

  final String category;
  final List<EducationVideo> videos;
  final ValueChanged<EducationVideo> onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    category,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                if (videos.isNotEmpty)
                  GestureDetector(
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => EducationCategoryPage(
                          category: category, videos: videos),
                    )),
                    child: const Row(
                      children: [
                        Text(
                          'Lihat semua',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.primary600,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 2),
                        Icon(Icons.chevron_right_rounded,
                            size: 16, color: AppColors.primary600),
                      ],
                    ),
                  )
                else
                  const Text(
                    '0 video',
                    style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w500),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: 210,
            child: videos.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: _EmptyPlaylistCard(),
                  )
                : ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    itemCount: videos.length,
                    itemBuilder: (_, i) => Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: _VideoCard(
                          video: videos[i], onTap: () => onTap(videos[i])),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}


class _EmptyPlaylistCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 19 / 6,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF8F8F8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFCCCCCC)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: const [
            Icon(Icons.video_library_outlined,
                size: 24, color: Color(0xFF757575)),
            SizedBox(width: 12),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Belum ada video',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF757575),
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Konten segera hadir',
                  style: TextStyle(fontSize: 12, color: Color(0xFFBDBDBD)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}


class _VideoCard extends StatelessWidget {
  const _VideoCard({required this.video, required this.onTap});

  final EducationVideo video;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 180,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Stack(
                children: [
                  Container(
                    width: 180,
                    height: 120,
                    color: AppColors.primary100,
                    child: video.thumbnailUrl.isNotEmpty
                        ? Image.network(video.thumbnailUrl, fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                const _ThumbnailPlaceholder())
                        : const _ThumbnailPlaceholder(),
                  ),
                  Positioned.fill(
                    child: Center(
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.play_arrow_rounded,
                            color: Colors.white, size: 26),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              video.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                height: 1.35,
                letterSpacing: -0.2,
              ),
            ),
            if (video.description.isNotEmpty) ...[
              const SizedBox(height: 3),
              Text(
                video.description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                  height: 1.4,
                ),
              ),
            ],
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
          size: 44, color: AppColors.primary500),
    );
  }
}
