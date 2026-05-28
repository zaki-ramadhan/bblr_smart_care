import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../data/models/education_video.dart';
import '../../../../../services/cloudinary_cache_manager.dart';
import '../../../../../services/cloudinary_service.dart';
import '../pages/education_category_page.dart';
import '../pages/education_detail_page.dart';

class PlaylistRow extends StatelessWidget {
  const PlaylistRow({super.key, required this.category, required this.videos});

  final String category;
  final List<EducationVideo> videos;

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
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (videos.isNotEmpty)
                  GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => EducationCategoryPage(
                          category: category,
                          videos: videos,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(
                          'Lihat semua',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: AppColors.primary600,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: AppColors.primary600,
                        ),
                      ],
                    ),
                  )
                else
                  Text(
                    '0 video',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: 210,
            child: videos.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 18),
                    child: EmptyPlaylistCard(),
                  )
                : ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    itemCount: videos.length,
                    itemBuilder: (_, i) => Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: VideoCard(video: videos[i]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class AdminPlaylistRow extends StatelessWidget {
  const AdminPlaylistRow({
    super.key,
    required this.category,
    required this.videos,
    required this.onEdit,
    required this.onDelete,
  });

  final String category;
  final List<EducationVideo> videos;
  final ValueChanged<EducationVideo> onEdit;
  final ValueChanged<EducationVideo> onDelete;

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
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text(
                  '${videos.length} video',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 210,
            child: videos.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 18),
                    child: EmptyPlaylistCard(),
                  )
                : ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    itemCount: videos.length,
                    itemBuilder: (_, i) => Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: AdminVideoCard(
                        video: videos[i],
                        onEdit: () => onEdit(videos[i]),
                        onDelete: () => onDelete(videos[i]),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class EmptyPlaylistCard extends StatelessWidget {
  const EmptyPlaylistCard({super.key});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 19 / 6,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.video_library_outlined,
                size: 20,
                color: AppColors.primary500,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Belum ada video',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Konten segera hadir',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class VideoCard extends StatelessWidget {
  const VideoCard({super.key, required this.video});

  final EducationVideo video;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => EducationDetailPage(video: video)),
      ),
      child: _VideoCardContent(video: video),
    );
  }
}

class AdminVideoCard extends StatelessWidget {
  const AdminVideoCard({
    super.key,
    required this.video,
    required this.onEdit,
    required this.onDelete,
  });

  final EducationVideo video;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => EducationDetailPage(video: video)),
      ),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  video.thumbnailUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: CloudinaryService.optimizeImageUrl(
                            video.thumbnailUrl,
                            width: 720,
                          ),
                          cacheManager: CloudinaryCacheManager.instance,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => const _ThumbnailPlaceholder(),
                          errorWidget: (_, __, ___) =>
                              const _ThumbnailPlaceholder(),
                        )
                      : const _ThumbnailPlaceholder(),
                  Center(
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          video.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                                height: 1.3,
                              ),
                        ),
                        if (video.description.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            video.description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AppColors.textMuted),
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_rounded, size: 20),
                    color: AppColors.primary600,
                    tooltip: 'Edit',
                    onPressed: onEdit,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_rounded, size: 20),
                    color: AppColors.danger,
                    tooltip: 'Hapus',
                    onPressed: onDelete,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
}

class _VideoCardContent extends StatelessWidget {
  const _VideoCardContent({required this.video});
  final EducationVideo video;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Stack(
              children: [
                _Thumbnail(video: video, height: 120),
                Positioned.fill(
                  child: Center(
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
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
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              height: 1.35,
            ),
          ),
          if (video.description.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              video.description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
            ),
          ],
        ],
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.video, required this.height});
  final EducationVideo video;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      height: height,
      color: AppColors.primary100,
      child: video.thumbnailUrl.isNotEmpty
          ? CachedNetworkImage(
              imageUrl: CloudinaryService.optimizeImageUrl(
                video.thumbnailUrl,
                width: 360,
              ),
              cacheManager: CloudinaryCacheManager.instance,
              fit: BoxFit.cover,
              placeholder: (_, __) => const _ThumbnailPlaceholder(),
              errorWidget: (_, __, ___) => const _ThumbnailPlaceholder(),
            )
          : const _ThumbnailPlaceholder(),
    );
  }
}

class _ThumbnailPlaceholder extends StatelessWidget {
  const _ThumbnailPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(
        Icons.video_library_rounded,
        size: 44,
        color: AppColors.primary500,
      ),
    );
  }
}
