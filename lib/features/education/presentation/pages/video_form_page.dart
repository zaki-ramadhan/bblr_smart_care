import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/constants/app_spacing.dart';
import '../../../../../data/models/education_video.dart';
import '../../../../../data/repositories/education_repository.dart';
import '../../../../../services/cloudinary_service.dart';
import '../widgets/education_form_widgets.dart';

class VideoFormPage extends StatefulWidget {
  const VideoFormPage({super.key, required this.repo, this.existing});

  final EducationRepository repo;
  final EducationVideo? existing;

  @override
  State<VideoFormPage> createState() => _VideoFormPageState();
}

class _VideoFormPageState extends State<VideoFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _cloudinary = CloudinaryService();

  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _urlCtrl;
  late String _category;

  String _uploadMode = 'url';
  File? _pickedFile;
  String? _pickedFileName;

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
      _showSnack('Format tidak didukung. Gunakan: ${EducationVideo.allowedExtensions.join(', ')}');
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
      if (mounted) setState(() => _previewError = 'Preview tidak tersedia untuk file ini.');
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
        setState(() => _previewError = 'Preview gagal dimuat. Pastikan URL valid dan dapat diakses.');
      }
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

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
        videoUrl = await _cloudinary.uploadFile(_pickedFile!, category: _category);
      } else {
        videoUrl = _cloudinary.validateAndNormalizeUrl(_urlCtrl.text);
      }

      final now = DateTime.now();
      final video = EducationVideo(
        id: widget.existing?.id ?? 'edu-${now.millisecondsSinceEpoch}',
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
          widget.existing != null ? 'Video berhasil diperbarui.' : 'Video berhasil ditambahkan.',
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
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else
            TextButton(
              onPressed: _save,
              child: Text(
                isEdit ? 'Simpan' : 'Tambah',
                style: const TextStyle(
                  color: AppColors.primary600,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            const EducationSectionLabel('Judul Video'),
            TextFormField(
              controller: _titleCtrl,
              decoration: educationInputDeco('Masukkan judul video'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Judul tidak boleh kosong.' : null,
            ),
            const SizedBox(height: AppSpacing.md),

            const EducationSectionLabel('Kategori'),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: educationInputDeco(null),
              items: EducationVideo.categories
                  .map((c) => DropdownMenuItem(
                      value: c,
                      child: Text(c, style: const TextStyle(fontSize: 14))))
                  .toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: AppSpacing.md),

            const EducationSectionLabel('Deskripsi'),
            TextFormField(
              controller: _descCtrl,
              decoration: educationInputDeco('Deskripsi singkat (opsional)'),
              maxLines: 3,
            ),
            const SizedBox(height: AppSpacing.md),

            const EducationSectionLabel('Sumber Video'),
            const SizedBox(height: 6),
            Row(
              children: [
                EducationModeChip(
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
                    if (_urlCtrl.text.isNotEmpty) _loadPreviewFromUrl(_urlCtrl.text);
                  },
                ),
                const SizedBox(width: 8),
                EducationModeChip(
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

            if (_uploadMode == 'url') ...[
              TextFormField(
                controller: _urlCtrl,
                decoration: educationInputDeco(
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
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                ),
              const SizedBox(height: 4),
              const Text(
                'Format didukung: mp4, mov, avi, mkv, webm. Video akan diupload ke Cloudinary.',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ],

            const SizedBox(height: AppSpacing.md),
            _buildPreview(),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildPreview() {
    if (_previewError != null) {
      return Container(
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
      );
    }
    if (_previewReady && _chewieController != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: AspectRatio(
          aspectRatio: _vpController!.value.aspectRatio,
          child: Chewie(controller: _chewieController!),
        ),
      );
    }
    if (_uploadMode == 'url' && _urlCtrl.text.isNotEmpty) {
      return Container(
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
              Text('Memuat preview...', style: TextStyle(color: AppColors.textMuted)),
            ],
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
