import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../data/models/education_video.dart';
import '../../../../data/repositories/education_repository.dart';
import '../../../../services/cloudinary_service.dart';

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
      if (mounted) setState(() => _error = 'Gagal memuat data. Periksa koneksi internet Anda.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _delete(EducationVideo video) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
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

  void _showSnack(String msg, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: success ? AppColors.success : AppColors.danger,
      behavior: SnackBarBehavior.floating,
    ));
  }

  void _openForm({EducationVideo? video}) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => _VideoFormPage(
          repo: _repo,
          existing: video,
        ),
      ),
    );
    if (result == true) _load(force: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Manajemen Edukasi'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Muat ulang',
            onPressed: () => _load(force: true),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah Video'),
        backgroundColor: AppColors.primary500,
        foregroundColor: Colors.white,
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
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off_rounded, size: 48, color: AppColors.textMuted),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 16),
              FilledButton(onPressed: _load, child: const Text('Coba Lagi')),
            ],
          ),
        ),
      );
    }
    if (_videos.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.video_library_outlined, size: 56, color: AppColors.textMuted),
            const SizedBox(height: 12),
            const Text('Belum ada video. Tambahkan video pertama.',
                style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () => _load(force: true),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.md, AppSpacing.md, AppSpacing.md, 100),
        itemCount: _videos.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (_, i) => _AdminVideoTile(
          video: _videos[i],
          onEdit: () => _openForm(video: _videos[i]),
          onDelete: () => _delete(_videos[i]),
        ),
      ),
    );
  }
}

class _AdminVideoTile extends StatelessWidget {
  const _AdminVideoTile({
    required this.video,
    required this.onEdit,
    required this.onDelete,
  });

  final EducationVideo video;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.primary100,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.play_circle_filled_rounded,
              color: AppColors.primary500, size: 28),
        ),
        title: Text(video.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text(video.category,
            style: const TextStyle(
                fontSize: 12, color: AppColors.primary700)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 20),
              color: AppColors.textSecondary,
              tooltip: 'Edit',
              onPressed: onEdit,
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, size: 20),
              color: AppColors.danger,
              tooltip: 'Hapus',
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Form Page ────────────────────────────────────────────────────────────────

class _VideoFormPage extends StatefulWidget {
  const _VideoFormPage({required this.repo, this.existing});

  final EducationRepository repo;
  final EducationVideo? existing;

  @override
  State<_VideoFormPage> createState() => _VideoFormPageState();
}

class _VideoFormPageState extends State<_VideoFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _cloudinary = CloudinaryService();

  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _urlCtrl;
  late String _category;

  // Upload mode: 'url' or 'file'
  String _uploadMode = 'url';
  File? _pickedFile;
  String? _pickedFileName;

  // Preview player
  VideoPlayerController? _vpController;
  ChewieController? _chewieController;
  bool _previewReady = false;
  String? _previewError;

  bool _saving = false;
  String? _urlValidationError;

  @override
  void initState() {
    super.initState();
    final v = widget.existing;
    _titleCtrl = TextEditingController(text: v?.title ?? '');
    _descCtrl = TextEditingController(text: v?.description ?? '');
    _urlCtrl = TextEditingController(text: v?.videoUrl ?? '');
    _category = v?.category ?? EducationVideo.categories.first;

    if (v != null && v.videoUrl.isNotEmpty) {
      _uploadMode = 'url';
      _loadPreviewFromUrl(v.videoUrl);
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _urlCtrl.dispose();
    _disposePlayer();
    super.dispose();
  }

  void _disposePlayer() {
    _chewieController?.dispose();
    _vpController?.dispose();
    _chewieController = null;
    _vpController = null;
    _previewReady = false;
    _previewError = null;
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: EducationVideo.allowedExtensions,
    );
    if (result == null || result.files.isEmpty) return;

    final picked = result.files.first;
    if (picked.path == null) {
      _showSnack('File tidak dapat diakses.');
      return;
    }

    final ext = picked.name.split('.').last.toLowerCase();
    if (!EducationVideo.allowedExtensions.contains(ext)) {
      _showSnack(
          'Format tidak didukung. Gunakan: ${EducationVideo.allowedExtensions.join(', ')}');
      return;
    }

    setState(() {
      _pickedFile = File(picked.path!);
      _pickedFileName = picked.name;
      _previewReady = false;
      _previewError = null;
    });
    _disposePlayer();
    _loadPreviewFromFile(_pickedFile!);
  }

  Future<void> _loadPreviewFromFile(File file) async {
    try {
      final vp = VideoPlayerController.file(file);
      await vp.initialize();
      final chewie = ChewieController(
        videoPlayerController: vp,
        autoPlay: false,
        looping: false,
        allowFullScreen: false,
      );
      if (mounted) {
        setState(() {
          _vpController = vp;
          _chewieController = chewie;
          _previewReady = true;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _previewError = 'Preview tidak tersedia untuk file ini.');
      }
    }
  }

  Future<void> _loadPreviewFromUrl(String url) async {
    if (!EducationVideo.isValidVideoUrl(url)) return;
    _disposePlayer();
    setState(() {
      _previewReady = false;
      _previewError = null;
    });
    try {
      final vp = VideoPlayerController.networkUrl(Uri.parse(url));
      await vp.initialize();
      final chewie = ChewieController(
        videoPlayerController: vp,
        autoPlay: false,
        looping: false,
        allowFullScreen: false,
      );
      if (mounted) {
        setState(() {
          _vpController = vp;
          _chewieController = chewie;
          _previewReady = true;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() =>
            _previewError = 'Preview gagal dimuat. Pastikan URL valid dan dapat diakses.');
      }
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    // Validate video source
    if (_uploadMode == 'url') {
      try {
        _cloudinary.validateAndNormalizeUrl(_urlCtrl.text);
      } on CloudinaryException catch (e) {
        setState(() => _urlValidationError = e.message);
        return;
      }
    } else if (_pickedFile == null) {
      _showSnack('Pilih file video terlebih dahulu.');
      return;
    }

    setState(() => _saving = true);

    try {
      String videoUrl;
      if (_uploadMode == 'file') {
        _showSnack('Mengupload video ke Cloudinary...');
        videoUrl = await _cloudinary.uploadFile(_pickedFile!);
      } else {
        videoUrl = _cloudinary.validateAndNormalizeUrl(_urlCtrl.text);
      }

      final now = DateTime.now();
      final video = EducationVideo(
        id: widget.existing?.id ??
            'edu-${now.millisecondsSinceEpoch}',
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        category: _category,
        videoUrl: videoUrl,
        thumbnailUrl: widget.existing?.thumbnailUrl ?? '',
        durationSeconds: _vpController?.value.duration.inSeconds ?? 0,
        createdAt: widget.existing?.createdAt ?? now,
      );

      if (widget.existing != null) {
        await widget.repo.updateVideo(video);
      } else {
        await widget.repo.addVideo(video);
      }

      if (mounted) {
        _showSnack(
          widget.existing != null
              ? 'Video berhasil diperbarui.'
              : 'Video berhasil ditambahkan.',
          success: true,
        );
        Navigator.of(context).pop(true);
      }
    } on CloudinaryException catch (e) {
      if (mounted) _showSnack(e.message);
    } catch (_) {
      if (mounted) _showSnack('Gagal menyimpan video. Coba lagi.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showSnack(String msg, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: success ? AppColors.success : AppColors.danger,
      behavior: SnackBarBehavior.floating,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Video' : 'Tambah Video'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        actions: [
          if (_saving)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(
                  child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))),
            )
          else
            TextButton(
              onPressed: _save,
              child: Text(isEdit ? 'Simpan' : 'Tambah',
                  style: const TextStyle(
                      color: AppColors.primary600, fontWeight: FontWeight.w700)),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            // ── Title ──
            _SectionLabel('Judul Video'),
            TextFormField(
              controller: _titleCtrl,
              decoration: _inputDeco('Masukkan judul video'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Judul tidak boleh kosong.' : null,
            ),
            const SizedBox(height: AppSpacing.md),

            // ── Category ──
            _SectionLabel('Kategori'),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: _inputDeco(null),
              items: EducationVideo.categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 14))))
                  .toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: AppSpacing.md),

            // ── Description ──
            _SectionLabel('Deskripsi'),
            TextFormField(
              controller: _descCtrl,
              decoration: _inputDeco('Deskripsi singkat (opsional)'),
              maxLines: 3,
            ),
            const SizedBox(height: AppSpacing.md),

            // ── Upload Mode Toggle ──
            _SectionLabel('Sumber Video'),
            const SizedBox(height: 6),
            Row(
              children: [
                _ModeChip(
                  label: 'Via URL',
                  icon: Icons.link_rounded,
                  selected: _uploadMode == 'url',
                  onTap: () {
                    setState(() {
                      _uploadMode = 'url';
                      _pickedFile = null;
                      _pickedFileName = null;
                      _urlValidationError = null;
                    });
                    _disposePlayer();
                    if (_urlCtrl.text.isNotEmpty) {
                      _loadPreviewFromUrl(_urlCtrl.text);
                    }
                  },
                ),
                const SizedBox(width: 8),
                _ModeChip(
                  label: 'File Lokal',
                  icon: Icons.upload_file_rounded,
                  selected: _uploadMode == 'file',
                  onTap: () {
                    setState(() {
                      _uploadMode = 'file';
                      _urlValidationError = null;
                    });
                    _disposePlayer();
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),

            // ── URL Input ──
            if (_uploadMode == 'url') ...[
              TextFormField(
                controller: _urlCtrl,
                decoration: _inputDeco(
                  'https://example.com/video.mp4',
                  helperText:
                      'URL harus diakhiri dengan ekstensi: ${EducationVideo.allowedExtensions.join(', ')}',
                  errorText: _urlValidationError,
                ),
                keyboardType: TextInputType.url,
                onChanged: (_) => setState(() => _urlValidationError = null),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'URL tidak boleh kosong.';
                  if (!EducationVideo.isValidVideoUrl(v.trim())) {
                    return 'URL harus diakhiri dengan ekstensi video yang valid.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    setState(() => _urlValidationError = null);
                    _loadPreviewFromUrl(_urlCtrl.text.trim());
                  },
                  icon: const Icon(Icons.play_arrow_rounded, size: 18),
                  label: const Text('Preview Video'),
                ),
              ),
            ],

            // ── File Picker ──
            if (_uploadMode == 'file') ...[
              OutlinedButton.icon(
                onPressed: _pickFile,
                icon: const Icon(Icons.folder_open_rounded, size: 18),
                label: Text(_pickedFileName ?? 'Pilih File Video'),
              ),
              if (_pickedFileName != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'File dipilih: $_pickedFileName',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary),
                  ),
                ),
              const SizedBox(height: 4),
              const Text(
                'Format didukung: mp4, mov, avi, mkv, webm. Video akan diupload ke Cloudinary.',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ],

            // ── Preview Player ──
            const SizedBox(height: AppSpacing.md),
            if (_previewError != null)
              Container(
                height: 160,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(_previewError!,
                        style: const TextStyle(color: Colors.white70),
                        textAlign: TextAlign.center),
                  ),
                ),
              )
            else if (_previewReady && _chewieController != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: _vpController!.value.aspectRatio,
                  child: Chewie(controller: _chewieController!),
                ),
              )
            else if (_uploadMode == 'url' && _urlCtrl.text.isNotEmpty)
              Container(
                height: 160,
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 8),
                      Text('Memuat preview...',
                          style: TextStyle(color: AppColors.textMuted)),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDeco(String? hint,
      {String? helperText, String? errorText}) {
    return InputDecoration(
      hintText: hint,
      helperText: helperText,
      errorText: errorText,
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text,
          style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: AppColors.textPrimary)),
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary100 : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: selected ? AppColors.primary500 : AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 16,
                color: selected ? AppColors.primary700 : AppColors.textMuted),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight:
                        selected ? FontWeight.w600 : FontWeight.normal,
                    color: selected
                        ? AppColors.primary700
                        : AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}
