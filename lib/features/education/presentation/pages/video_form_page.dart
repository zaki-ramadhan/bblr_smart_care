import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';import '../../../../../core/constants/app_spacing.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../data/models/education_video.dart';
import '../../../../../data/repositories/education_repository.dart';
import '../../../../../services/cloudinary_service.dart';
import '../widgets/education_form_widgets.dart';
import '../widgets/video_preview_widget.dart';
import '../widgets/video_source_picker.dart';

class VideoFormSheet extends StatefulWidget {
  const VideoFormSheet({super.key, required this.repo, this.existing});

  final EducationRepository repo;
  final EducationVideo? existing;

  /// Opens the sheet and returns true if saved successfully.
  static Future<bool?> show(
    BuildContext context, {
    required EducationRepository repo,
    EducationVideo? existing,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      sheetAnimationStyle: const AnimationStyle(
        duration: Duration(milliseconds: 260),
        reverseDuration: Duration(milliseconds: 200),
      ),
      builder: (_) => VideoFormSheet(repo: repo, existing: existing),
    );
  }

  @override
  State<VideoFormSheet> createState() => _VideoFormSheetState();
}

class _VideoFormSheetState extends State<VideoFormSheet> {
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
  bool _previewLoading = false;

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
    if (v != null && v.videoUrl.isNotEmpty) _loadPreviewFromUrl(v.videoUrl);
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
    _previewLoading = false;
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: EducationVideo.allowedExtensions,
    );
    if (result == null || result.files.isEmpty) return;
    final picked = result.files.first;
    if (picked.path == null) { _showSnack('File tidak dapat diakses.'); return; }
    final ext = picked.name.split('.').last.toLowerCase();
    if (!EducationVideo.allowedExtensions.contains(ext)) {
      _showSnack('Format tidak didukung. Gunakan: ${EducationVideo.allowedExtensions.join(', ')}');
      return;
    }
    setState(() {
      _pickedFile = File(picked.path!);
      _pickedFileName = picked.name;
    });
    _disposePlayer();
    _loadPreviewFromFile(_pickedFile!);
  }

  Future<void> _loadPreviewFromFile(File file) async {
    setState(() => _previewLoading = true);
    try {
      final vp = VideoPlayerController.file(file);
      await vp.initialize();
      final chewie = ChewieController(videoPlayerController: vp, autoPlay: false, looping: false, allowFullScreen: false);
      if (mounted) setState(() { _vpController = vp; _chewieController = chewie; _previewReady = true; _previewLoading = false; });
    } catch (_) {
      if (mounted) setState(() { _previewError = 'Preview tidak tersedia untuk file ini.'; _previewLoading = false; });
    }
  }

  Future<void> _loadPreviewFromUrl(String url) async {
    if (!EducationVideo.isValidVideoUrl(url)) return;
    _disposePlayer();
    setState(() => _previewLoading = true);
    try {
      final vp = VideoPlayerController.networkUrl(Uri.parse(url));
      await vp.initialize();
      final chewie = ChewieController(videoPlayerController: vp, autoPlay: false, looping: false, allowFullScreen: false);
      if (mounted) setState(() { _vpController = vp; _chewieController = chewie; _previewReady = true; _previewLoading = false; });
    } catch (_) {
      if (mounted) setState(() { _previewError = 'Preview gagal dimuat. Pastikan URL valid dan dapat diakses.'; _previewLoading = false; });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_uploadMode == 'url') {
      try {
        _cloudinary.validateAndNormalizeUrl(_urlCtrl.text);
      } on VideoUploadException catch (e) {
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
        _showSnack('Sedang mengupload video, mohon tunggu...');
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

      if (mounted) Navigator.of(context).pop(true);
    } on VideoUploadException catch (e) {
      if (mounted) _showSnack(e.message);
    } catch (_) {
      if (mounted) _showSnack('Gagal menyimpan video. Periksa koneksi internet Anda dan coba lagi.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showSnack(String msg, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: success ? AppColors.success : AppColors.danger,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 0, 20, bottom + 24),
      child: Form(
        key: _formKey,
        child: ListView(
          shrinkWrap: true,
          children: [
            // ── Handle ────────────────────────────────────────────────
            const SizedBox(height: 12),
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Header ────────────────────────────────────────────────
            Row(
              children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primary50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.video_library_rounded,
                      size: 20, color: AppColors.primary600),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEdit ? 'Edit Video' : 'Tambah Video',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        isEdit ? 'Perbarui informasi video edukasi.' : 'Isi detail video edukasi baru.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textMuted,
                            ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: AppColors.textMuted),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // ── Judul ─────────────────────────────────────────────────
            const EducationSectionLabel('Judul Video'),
            _ClearableFormField(
              controller: _titleCtrl,
              decoration: educationInputDeco('Masukkan judul video'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Judul tidak boleh kosong.' : null,
            ),
            const SizedBox(height: AppSpacing.md),

            // ── Kategori + Deskripsi side by side (label atas) ────────
            const EducationSectionLabel('Kategori'),
            AppDropdownField<String>(
              value: _category,
              items: EducationVideo.categories,
              label: 'Pilih Kategori',
              onChanged: (v) => setState(() => _category = v),
            ),
            const SizedBox(height: AppSpacing.md),

            const EducationSectionLabel('Deskripsi (opsional)'),
            _ClearableFormField(
              controller: _descCtrl,
              decoration: educationInputDeco('Deskripsi singkat tentang video ini'),
              maxLines: 2,
            ),
            const SizedBox(height: AppSpacing.md),

            // ── Sumber video ──────────────────────────────────────────
            const EducationSectionLabel('Sumber Video'),
            const SizedBox(height: 6),
            VideoSourcePicker(
              uploadMode: _uploadMode,
              urlCtrl: _urlCtrl,
              urlValidationError: _urlValidationError,
              pickedFileName: _pickedFileName,
              previewLoading: _previewLoading,
              onModeUrl: () {
                setState(() {
                  _uploadMode = 'url';
                  _pickedFile = null;
                  _pickedFileName = null;
                  _urlValidationError = null;
                });
                _disposePlayer();
                if (_urlCtrl.text.isNotEmpty) _loadPreviewFromUrl(_urlCtrl.text);
              },
              onModeFile: () {
                setState(() { _uploadMode = 'file'; _urlValidationError = null; });
                _disposePlayer();
              },
              onPickFile: _pickFile,
              onPreview: () {
                setState(() => _urlValidationError = null);
                _loadPreviewFromUrl(_urlCtrl.text.trim());
              },
            ),

            // ── Preview ───────────────────────────────────────────────
            if (_previewLoading || _previewError != null || _previewReady) ...[
              const SizedBox(height: AppSpacing.md),
              VideoPreviewWidget(
                loading: _previewLoading,
                error: _previewError,
                chewieController: _chewieController,
                vpController: _vpController,
              ),
            ],

            const SizedBox(height: AppSpacing.lg),

            // ── CTA ───────────────────────────────────────────────────
            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 20, width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    )
                  : Text(isEdit ? 'Simpan Perubahan' : 'Tambah Video'),
            ),
          ],
        ),
      ),
    );
  }
}


/// TextFormField dengan clear button (X) di sisi kanan.
class _ClearableFormField extends StatefulWidget {
  const _ClearableFormField({
    required this.controller,
    required this.decoration,
    this.validator,
    this.keyboardType,
    this.onChanged,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final InputDecoration decoration;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final int maxLines;

  @override
  State<_ClearableFormField> createState() => _ClearableFormFieldState();
}

class _ClearableFormFieldState extends State<_ClearableFormField> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_rebuild);
  }

  void _rebuild() => setState(() {});

  @override
  void dispose() {
    widget.controller.removeListener(_rebuild);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasClear = widget.controller.text.isNotEmpty && widget.maxLines == 1;
    return TextFormField(
      controller: widget.controller,
      decoration: widget.decoration.copyWith(
        suffixIcon: hasClear
            ? IconButton(
                icon: const Icon(Icons.close_rounded,
                    size: 18, color: AppColors.textMuted),
                onPressed: () {
                  widget.controller.clear();
                  widget.onChanged?.call('');
                },
              )
            : widget.decoration.suffixIcon,
      ),
      validator: widget.validator,
      keyboardType: widget.keyboardType,
      onChanged: widget.onChanged,
      maxLines: widget.maxLines,
    );
  }
}
