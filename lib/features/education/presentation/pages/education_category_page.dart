import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/education_video.dart';
import '../../../../services/cloudinary_cache_manager.dart';
import '../../../../services/cloudinary_service.dart';
import 'education_detail_page.dart';

class EducationCategoryPage extends StatelessWidget {
  const EducationCategoryPage({
    super.key,
    required this.category,
    required this.videos,
  });

  final String category;
  final List<EducationVideo> videos;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(category),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: videos.isEmpty
          ? const Center(
              child: Text('Belum ada video untuk kategori ini.',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              itemCount: videos.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _SlimVideoCard(
                video: videos[i],
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => EducationDetailPage(video: videos[i]),
                  ),
                ),
              ),
            ),
    );
  }
}

class _SlimVideoCard extends StatelessWidget {
  const _SlimVideoCard({required this.video, required this.onTap});

  final EducationVideo video;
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
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(14)),
                child: Stack(
                  children: [
                    Container(
                      width: 144,
                      height: 81,
                      color: AppColors.primary100,
                      child: video.thumbnailUrl.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: CloudinaryService.optimizeImageUrl(
                                video.thumbnailUrl,
                                width: 280,
                              ),
                              cacheManager: CloudinaryCacheManager.instance,
                              fit: BoxFit.cover,
                              placeholder: (_, __) =>
                                  const _ThumbPlaceholder(),
                              errorWidget: (_, __, ___) =>
                                  const _ThumbPlaceholder(),
                            )
                          : const _ThumbPlaceholder(),
                    ),
                    Positioned.fill(
                      child: Center(
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.45),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.play_arrow_rounded,
                              color: Colors.white, size: 20),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        video.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          height: 1.2,
                        ),
                      ),
                      if (video.description.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          video.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(right: 10),
                child: Icon(Icons.chevron_right_rounded,
                    size: 24, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThumbPlaceholder extends StatelessWidget {
  const _ThumbPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(Icons.video_library_rounded,
          size: 28, color: AppColors.primary500),
    );
  }
}
