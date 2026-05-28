import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:get_thumbnail_video/get_thumbnail_video.dart';
import 'package:get_thumbnail_video/video_thumbnail.dart';
import 'package:path_provider/path_provider.dart';
import '../../../../../core/constants/app_spacing.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../data/models/education_video.dart';
import '../../../../../data/repositories/education_repository.dart';
import '../../../../../services/cloudinary_service.dart';
import '../widgets/education_form_widgets.dart';
import '../../../../../services/upload_notification_service.dart';
import '../widgets/video_preview_widget.dart';
import '../widgets/video_source_picker.dart';

class VideoFormSheet extends StatefulWidget {
  const VideoFormSheet({super.key, required this.repo, this.existing, this.initialCategory, this.onUploadComplete});

  final EducationRepository repo;
  final EducationVideo? existing;
  final String? initialCategory;
  final VoidCallback? onUploadComplete;

  static Future<void> show(
    BuildContext context, {
    required EducationRepository repo,
    EducationVideo? existing,
    String? initialCategory,
    VoidCallback? onUploadComplete,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      sheetAnimationStyle: const AnimationStyle(
        duration: Duration(milliseconds: 260),
        reverseDuration: Duration(milliseconds: 200),
      ),
      builder: (_) => VideoFormSheet(
        repo: repo,
        existing: existing,
        initialCategory: initialCategory,
        onUploadComplete: onUploadComplete,
      ),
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
  List<String> _categories = EducationVideo.categories;

  String _uploadMode = 'url';
  File? _pickedFile;
  String? _pickedFileName;
  File? _capturedThumbnail;
  bool _isCapturing = false;

  VideoPlayerController? _vpController;
  ChewieController? _chewieController;
  bool _previewReady = false;
  String? _previewError;
  bool _previewLoading = false;

  String? _urlValidationError;

  @override
  void initState() {
    super.initState();
    final v = widget.existing;
    _titleCtrl = TextEditingController(text: v?.title ?? '');
    _descCtrl = TextEditingController(text: v?.description ?? '');
    _urlCtrl = TextEditingController(text: v?.videoUrl ?? '');
    _category = v?.category ?? widget.initialCategory ?? EducationVideo.categories.first;
    if (v != null && v.videoUrl.isNotEmpty) _loadPreviewFromUrl(v.videoUrl);
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final cats = await widget.repo.getCategories();
    if (!mounted) return;
    setState(() {
      _categories = cats;
      if (!_categories.contains(_category) && _categories.isNotEmpty) {
        _category = _categories.first;
      }
    });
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
      _pickedFile = File(picked.path!);
      _pickedFileName = picked.name;
      _capturedThumbnail = null;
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

  Future<void> _captureThumbnail() async {
    if (_vpController == null || !_vpController!.value.isInitialized) return;
    
    setState(() => _isCapturing = true);
    try {
      final fileName = await VideoThumbnail.thumbnailFile(
        video: _uploadMode == 'file' ? _pickedFile!.path : _urlCtrl.text,
        thumbnailPath: (await getTemporaryDirectory()).path,
        imageFormat: ImageFormat.JPEG,
        maxHeight: 480,
        quality: 75,
        timeMs: _vpController!.value.position.inMilliseconds,
      );

      if (fileName != null && mounted) {
        final String path = fileName is String ? fileName : (fileName as dynamic).path;
        setState(() {
          _capturedThumbnail = File(path);
          _isCapturing = false;
        });
        _showSnack('Thumbnail berhasil diambil dari posisi video saat ini.', isError: false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isCapturing = false);
        _showSnack('Gagal mengambil thumbnail.');
      }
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

    final title = _titleCtrl.text.trim();
    final desc = _descCtrl.text.trim();
    final category = _category;
    final uploadMode = _uploadMode;
    final pickedFile = _pickedFile;
    final urlText = _urlCtrl.text.trim();
    final durationSeconds = _vpController?.value.duration.inSeconds ?? 0;
    final existing = widget.existing;
    final repo = widget.repo;

    if (mounted) Navigator.of(context).pop(false);

    final notif = UploadNotificationService.instance;
    notif.showLoading(uploadMode == 'file'
        ? 'Mengupload video ke server...'
        : 'Menyimpan video...');

    try {
      String videoUrl;
      String thumbnailUrl = existing?.thumbnailUrl ?? '';

      if (uploadMode == 'file') {
        videoUrl = await _cloudinary.uploadFile(pickedFile!, category: category);
      } else {
        videoUrl = _cloudinary.validateAndNormalizeUrl(urlText);
      }

      // Upload captured thumbnail if exists
      if (_capturedThumbnail != null) {
        notif.showLoading('Mengupload thumbnail...');
        thumbnailUrl = await _cloudinary.uploadImage(_capturedThumbnail!);
      } else if (thumbnailUrl.isEmpty && videoUrl.contains('res.cloudinary.com')) {
        // Auto generate Cloudinary thumbnail if not set
        thumbnailUrl = videoUrl
            .replaceAll('/video/upload/', '/video/upload/c_fill,h_480,w_720,f_jpg/auto/')
            .replaceAll(RegExp(r'\.(mp4|mov|m4v|webm)$', caseSensitive: false), '.jpg');
      }

      final now = DateTime.now();
      final video = EducationVideo(
        id: existing?.id ?? 'edu-${now.millisecondsSinceEpoch}',
        title: title,
        description: desc,
        category: category,
        videoUrl: videoUrl,
        thumbnailUrl: thumbnailUrl,
        durationSeconds: durationSeconds,
        createdAt: existing?.createdAt ?? now,
      );

      if (existing != null) {
        await repo.updateVideo(video);
      } else {
        await repo.addVideo(video);
      }

      notif.showSuccess(existing != null
          ? 'Video berhasil diperbarui.'
          : 'Video berhasil ditambahkan.');
      widget.onUploadComplete?.call();
    } on VideoUploadException catch (e) {
      notif.showError(e.message);
    } catch (_) {
      notif.showError('Gagal menyimpan video. Periksa koneksi internet Anda.');
    }
  }

  void _showSnack(String msg, {bool isError = true}) {
    if (isError) {
      UploadNotificationService.instance.showError(msg);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
      );
    }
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

            const EducationSectionLabel('Judul Video'),
            _ClearableFormField(
              controller: _titleCtrl,
              decoration: educationInputDeco('Masukkan judul video'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Judul tidak boleh kosong.' : null,
            ),
            const SizedBox(height: AppSpacing.md),

            const EducationSectionLabel('Kategori'),
            AppDropdownField<String>(
              value: _category,
              items: _categories,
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
                  _capturedThumbnail = null;
                  _urlValidationError = null;
                });
                _disposePlayer();
                if (_urlCtrl.text.isNotEmpty) _loadPreviewFromUrl(_urlCtrl.text);
              },
              onModeFile: () {
                setState(() { 
                  _uploadMode = 'file'; 
                  _urlValidationError = null; 
                  _capturedThumbnail = null;
                });
                _disposePlayer();
              },
              onPickFile: _pickFile,
              onPreview: () {
                setState(() => _urlValidationError = null);
                _loadPreviewFromUrl(_urlCtrl.text.trim());
              },
            ),

            if (_previewLoading || _previewError != null || _previewReady) ...[
              const SizedBox(height: AppSpacing.md),
              VideoPreviewWidget(
                loading: _previewLoading,
                error: _previewError,
                chewieController: _chewieController,
                vpController: _vpController,
              ),
              if (_previewReady) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _isCapturing ? null : _captureThumbnail,
                        icon: _isCapturing 
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.camera_alt_rounded, size: 18),
                        label: Text(_isCapturing ? 'Mengambil...' : 'Ambil Thumbnail dari Video'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary600,
                          side: const BorderSide(color: AppColors.primary200),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
                if (_capturedThumbnail != null) ...[
                  const SizedBox(height: 12),
                  const Text('Preview Thumbnail Terpilih:', 
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Stack(
                      children: [
                        Image.file(
                          _capturedThumbnail!,
                          height: 120,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                        Positioned(
                          right: 8, top: 8,
                          child: GestureDetector(
                            onTap: () => setState(() => _capturedThumbnail = null),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                              child: const Icon(Icons.close, size: 16, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ],

            const SizedBox(height: AppSpacing.lg),

            ElevatedButton(
              onPressed: _save,
              child: Text(isEdit ? 'Simpan Perubahan' : 'Tambah Video'),
            ),
          ],
        ),
      ),
    );
  }
}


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
