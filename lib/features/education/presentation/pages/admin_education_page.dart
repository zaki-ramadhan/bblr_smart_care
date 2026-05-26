import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/navigation/app_tab.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_shell_scaffold.dart';
import '../../../../data/models/education_video.dart';
import '../../../../data/repositories/education_repository.dart';
import 'video_form_page.dart' show VideoFormSheet;
import '../widgets/admin_education_widgets.dart';

class AdminEducationPage extends StatefulWidget {
  const AdminEducationPage({super.key});

  @override
  State<AdminEducationPage> createState() => _AdminEducationPageState();
}

class _AdminEducationPageState extends State<AdminEducationPage> {
  final _repo = EducationRepository();
  List<EducationVideo> _videos = [];
  bool _loading = true;
  String? _error;
  String _selectedCategory = 'Semua';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool force = false}) async {
    setState(() { _loading = true; _error = null; });
    try {
      final videos = await _repo.getVideos(forceRefresh: force);
      if (mounted) setState(() => _videos = videos);
    } catch (_) {
      if (mounted) setState(() => _error = 'Gagal memuat data. Periksa koneksi internet Anda.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _delete(EducationVideo video) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus Video'),
        content: Text('Hapus "${video.title}"? Tindakan ini tidak dapat dibatalkan.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await _repo.deleteVideo(video.id);
      if (mounted) {
        _showSnack('Video berhasil dihapus.', success: true);
        _load(force: true);
      }
    } catch (_) {
      if (mounted) _showSnack('Gagal menghapus video. Coba lagi.');
    }
  }

  Future<void> _openForm({EducationVideo? video}) async {
    final result = await VideoFormSheet.show(
      context,
      repo: _repo,
      existing: video,
    );
    if (result == true) _load(force: true);
  }

  void _showSnack(String msg, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: success ? AppColors.success : AppColors.danger,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  List<String> get _categories {
    final cats = _videos.map((v) => v.category).toSet().toList()..sort();
    return ['Semua', ...cats];
  }

  List<EducationVideo> get _filtered => _selectedCategory == 'Semua'
      ? _videos
      : _videos.where((v) => v.category == _selectedCategory).toList();

  @override
  Widget build(BuildContext context) {
    return AppShellScaffold(
      currentTab: AppTab.home,
      title: 'Edukasi',
      subtitle: 'Kelola video edukasi untuk pengguna.',
      showAlertAction: false,
      appBarAction: _loading
          ? const Padding(
              padding: EdgeInsets.only(right: 10),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          : IconButton(
              icon: const Icon(Icons.refresh_rounded),
              tooltip: 'Muat ulang',
              onPressed: () => _load(force: true),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openForm,
        backgroundColor: AppColors.primary500,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add_rounded),
      ),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_loading) {
      return const Center(heightFactor: 6, child: CircularProgressIndicator());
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

    if (_videos.isEmpty) {
      return AppEmptyState(
        title: 'Belum ada video edukasi',
        description: 'Tambahkan video edukasi pertama untuk ditampilkan kepada pengguna.',
        actionLabel: 'Tambah Video',
        onAction: _openForm,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Summary
        Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.primary50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.video_library_rounded,
                  size: 18, color: AppColors.primary600),
            ),
            const SizedBox(width: 10),
            Text(
              '${_videos.length} video  ·  ${_categories.length - 1} kategori',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),

        // Category filter chips
        CategoryFilterChips(
          categories: _categories,
          videos: _videos,
          selected: _selectedCategory,
          onSelect: (cat) => setState(() => _selectedCategory = cat),
        ),
        const SizedBox(height: AppSpacing.md),

        // Video list
        if (_filtered.isEmpty)
          Center(
            child: Text(
              'Tidak ada video di kategori "$_selectedCategory".',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                for (int i = 0; i < _filtered.length; i++) ...[
                  if (i > 0) const Divider(height: 1, indent: 66),
                  VideoTile(
                    video: _filtered[i],
                    onEdit: () => _openForm(video: _filtered[i]),
                    onDelete: () => _delete(_filtered[i]),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
