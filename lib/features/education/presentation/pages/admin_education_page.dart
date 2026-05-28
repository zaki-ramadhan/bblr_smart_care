import 'package:flutter/material.dart';

import '../../../../core/navigation/app_tab.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shell_scaffold.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/modals/app_confirm_dialog.dart';
import '../../../../data/repositories/education_repository.dart';
import '../../../../services/upload_notification_service.dart';
import 'admin_education_category_page.dart';

class AdminEducationPage extends StatefulWidget {
  const AdminEducationPage({super.key});

  @override
  State<AdminEducationPage> createState() => _AdminEducationPageState();
}

class _AdminEducationPageState extends State<AdminEducationPage> {
  final _repo = EducationRepository();
  List<String> _categories = [];
  Map<String, int> _counts = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool force = false}) async {
    setState(() => _loading = true);
    try {
      final cats = await _repo.getCategories(forceRefresh: force);
      final videos = await _repo.getVideos(forceRefresh: force);
      if (mounted) {
        setState(() {
          _categories = cats;
          _counts = {for (final c in cats) c: videos.where((v) => v.category == c).length};
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openCategory(String category) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => AdminEducationCategoryPage(
        category: category,
        repo: _repo,
        onChanged: () => _load(force: true),
      ),
    ));
  }

  Future<void> _showAddSheet() async {
    final ctrl = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final bottom = MediaQuery.of(ctx).viewInsets.bottom;
          return Container(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: EdgeInsets.fromLTRB(20, 16, 20, bottom + 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Tambah Kategori', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                const SizedBox(height: 12),
                TextField(
                  controller: ctrl,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    hintText: 'Nama kategori baru',
                    filled: true,
                    fillColor: AppColors.background,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary500, width: 1.5)),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      final name = ctrl.text.trim();
                      if (name.isEmpty) return;
                      final alreadyExists = _categories.contains(name);
                      Navigator.pop(ctx);
                      if (alreadyExists) {
                        UploadNotificationService.instance.showError('Kategori "$name" sudah ada.');
                        return;
                      }
                      UploadNotificationService.instance.showLoading('Menambah kategori...');
                      try {
                        await _repo.addCategory(name);
                        UploadNotificationService.instance.showSuccess('Kategori "$name" berhasil ditambahkan.');
                        if (mounted) _load(force: true);
                      } catch (_) {
                        UploadNotificationService.instance.showError('Gagal menambah kategori. Coba lagi.');
                      }
                    },
                    child: const Text('Tambah'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _deleteCategory(String category) async {
    final count = _counts[category] ?? 0;
    final confirm = await AppConfirmDialog.show(
      context,
      title: 'Hapus Kategori',
      message: count > 0
          ? 'Kategori "$category" memiliki $count video. Menghapus kategori tidak menghapus videonya. Lanjutkan?'
          : 'Hapus kategori "$category"?',
      confirmLabel: 'Hapus',
      isDestructive: true,
    );
    if (!confirm) return;
    UploadNotificationService.instance.showLoading('Menghapus kategori...');
    try {
      await _repo.deleteCategory(category);
      UploadNotificationService.instance.showSuccess('Kategori "$category" berhasil dihapus.');
      if (mounted) _load(force: true);
    } catch (_) {
      UploadNotificationService.instance.showError('Gagal menghapus kategori. Coba lagi.');
    }
  }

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
              child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
            )
          : IconButton(
              icon: const Icon(Icons.refresh_rounded),
              tooltip: 'Muat ulang',
              onPressed: () => _load(force: true),
            ),
      body: _loading
          ? const Center(heightFactor: 6, child: CircularProgressIndicator())
          : _categories.isEmpty
              ? AppEmptyState(
                  title: 'Belum ada kategori edukasi',
                  description: 'Daftar kategori video edukasi masih kosong. Silakan tambahkan kategori baru untuk mulai mengelola konten.',
                  actionLabel: 'Tambah Kategori Pertama',
                  onAction: _showAddSheet,
                )
              : Column(
                  children: [
                    for (int i = 0; i < _categories.length; i++) ...[
                      if (i > 0) const SizedBox(height: 10),
                      _CategoryTile(
                        category: _categories[i],
                        videoCount: _counts[_categories[i]] ?? 0,
                        onTap: () => _openCategory(_categories[i]),
                        onDelete: () => _deleteCategory(_categories[i]),
                      ),
                    ],
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _showAddSheet,
                        icon: const Icon(Icons.add_rounded, size: 20),
                        label: const Text('Tambah Kategori'),
                      ),
                    ),
                  ],
                ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.videoCount,
    required this.onTap,
    required this.onDelete,
  });

  final String category;
  final int videoCount;
  final VoidCallback onTap;
  final VoidCallback onDelete;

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
                width: 42, height: 42,
                decoration: BoxDecoration(color: AppColors.primary50, borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.video_library_rounded, size: 22, color: AppColors.primary600),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(category, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    const SizedBox(height: 2),
                    Text('$videoCount video', style: const TextStyle(fontSize: 14, color: AppColors.textMuted)),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, size: 20),
                color: AppColors.danger,
                tooltip: 'Hapus kategori',
                onPressed: onDelete,
              ),
              const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

