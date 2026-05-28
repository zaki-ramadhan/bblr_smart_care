import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/modals/app_confirm_dialog.dart';
import '../../../../data/models/education_video.dart';
import '../../../../data/repositories/education_repository.dart';
import '../../../../services/cloudinary_cache_manager.dart';
import '../../../../services/cloudinary_service.dart';
import '../../../../services/upload_notification_service.dart';
import 'education_detail_page.dart';
import 'video_form_page.dart' show VideoFormSheet;

class AdminEducationCategoryPage extends StatefulWidget {
  const AdminEducationCategoryPage({
    super.key,
    required this.category,
    required this.repo,
    required this.onChanged,
  });

  final String category;
  final EducationRepository repo;
  final VoidCallback onChanged;

  @override
  State<AdminEducationCategoryPage> createState() =>
      _AdminEducationCategoryPageState();
}

class _AdminEducationCategoryPageState
    extends State<AdminEducationCategoryPage> {
  List<EducationVideo> _videos = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool force = false}) async {
    setState(() => _loading = true);
    try {
      final all = await widget.repo.getVideos(forceRefresh: force);
      if (mounted) {
        setState(() =>
            _videos = all.where((v) => v.category == widget.category).toList());
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _delete(EducationVideo video) async {
    final confirm = await AppConfirmDialog.show(
      context,
      title: 'Hapus Video',
      message: 'Hapus "${video.title}"? Tindakan ini tidak dapat dibatalkan.',
      confirmLabel: 'Hapus',
      isDestructive: true,
    );
    if (!confirm) return;
    UploadNotificationService.instance.showLoading('Menghapus video...');
    try {
      await widget.repo.deleteVideo(video.id);
      UploadNotificationService.instance.showSuccess('Video berhasil dihapus.');
      widget.onChanged();
      if (mounted) _load(force: true);
    } catch (_) {
      UploadNotificationService.instance.showError('Gagal menghapus video. Coba lagi.');
    }
  }

  Future<void> _openForm({EducationVideo? video}) async {
    await VideoFormSheet.show(
      context,
      repo: widget.repo,
      existing: video,
      initialCategory: video == null ? widget.category : null,
      onUploadComplete: () {
        widget.onChanged();
        _load(force: true);
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.category),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => _load(force: true),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openForm,
        backgroundColor: AppColors.primary500,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add_rounded),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _videos.isEmpty
              ? ListView(
                  padding: const EdgeInsets.all(18),
                  children: [
                    AppEmptyState(
                      title: 'Belum ada video',
                      description:
                          'Tambahkan video untuk kategori ${widget.category}.',
                      actionLabel: 'Tambah Video',
                      onAction: _openForm,
                    ),
                  ],
                )
              : RefreshIndicator(
                  onRefresh: () => _load(force: true),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                    itemCount: _videos.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => _AdminVideoCard(
                      video: _videos[i],
                      onEdit: () => _openForm(video: _videos[i]),
                      onDelete: () => _delete(_videos[i]),
                    ),
                  ),
                ),
    );
  }
}

class _AdminVideoCard extends StatelessWidget {
  const _AdminVideoCard({
    required this.video,
    required this.onEdit,
    required this.onDelete,
  });

  final EducationVideo video;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => EducationDetailPage(video: video)),
        ),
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
                            placeholder: (_, __) => const _ThumbPlaceholder(),
                            errorWidget: (_, __, ___) =>
                                const _ThumbPlaceholder(),
                          )
                        : const _ThumbPlaceholder(),
                    Center(
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.play_arrow_rounded,
                            color: Colors.white, size: 28),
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
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              height: 1.3,
                            ),
                          ),
                          if (video.description.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              video.description,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textMuted,
                              ),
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

class _ThumbPlaceholder extends StatelessWidget {
  const _ThumbPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primary100,
      child: const Center(
        child: Icon(Icons.video_library_rounded,
            size: 44, color: AppColors.primary500),
      ),
    );
  }
}
