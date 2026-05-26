import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../data/models/education_video.dart';
import 'education_form_widgets.dart';

/// Toggle chips + URL field or file picker button for selecting video source.
class VideoSourcePicker extends StatelessWidget {
  const VideoSourcePicker({
    super.key,
    required this.uploadMode,
    required this.urlCtrl,
    required this.urlValidationError,
    required this.pickedFileName,
    required this.previewLoading,
    required this.onModeUrl,
    required this.onModeFile,
    required this.onPickFile,
    required this.onPreview,
  });

  final String uploadMode;
  final TextEditingController urlCtrl;
  final String? urlValidationError;
  final String? pickedFileName;
  final bool previewLoading;
  final VoidCallback onModeUrl;
  final VoidCallback onModeFile;
  final VoidCallback onPickFile;
  final VoidCallback onPreview;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: EducationModeChip(
                label: 'Via URL',
                icon: Icons.link_rounded,
                selected: uploadMode == 'url',
                onTap: onModeUrl,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: EducationModeChip(
                label: 'File Lokal',
                icon: Icons.upload_file_rounded,
                selected: uploadMode == 'file',
                onTap: onModeFile,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (uploadMode == 'url') ...[
          _UrlField(
            controller: urlCtrl,
            validationError: urlValidationError,
            previewLoading: previewLoading,
            onPreview: onPreview,
          ),
          const SizedBox(height: 6),
          Text(
            'Ekstensi yang didukung: ${EducationVideo.allowedExtensions.join(', ')}',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: AppColors.textMuted),
          ),
        ],
        if (uploadMode == 'file') ...[
          OutlinedButton.icon(
            onPressed: onPickFile,
            icon: const Icon(Icons.folder_open_rounded, size: 18),
            label: Text(
              pickedFileName ?? 'Pilih File Video',
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(
              'Format: ${EducationVideo.allowedExtensions.join(', ')}. Video akan diproses dan disimpan ke server.',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppColors.textMuted),
            ),
          ),
        ],
      ],
    );
  }
}

class _UrlField extends StatefulWidget {
  const _UrlField({
    required this.controller,
    required this.onPreview,
    this.validationError,
    this.previewLoading = false,
  });

  final TextEditingController controller;
  final String? validationError;
  final bool previewLoading;
  final VoidCallback onPreview;

  @override
  State<_UrlField> createState() => _UrlFieldState();
}

class _UrlFieldState extends State<_UrlField> {
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
  }

  void _onChanged() {
    setState(() {}); // rebuild for clear button
    _debounce?.cancel();
    final url = widget.controller.text.trim();
    if (EducationVideo.isValidVideoUrl(url)) {
      _debounce = Timer(const Duration(milliseconds: 800), widget.onPreview);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    widget.controller.removeListener(_onChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      keyboardType: TextInputType.url,
      decoration: educationInputDeco(
        'https://example.com/video.mp4',
        errorText: widget.validationError,
      ).copyWith(
        suffixIcon: widget.previewLoading
            ? const Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            : widget.controller.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close_rounded,
                        size: 18, color: AppColors.textMuted),
                    onPressed: widget.controller.clear,
                  )
                : null,
      ),
      validator: (v) {
        if (v == null || v.trim().isEmpty) return 'URL tidak boleh kosong.';
        if (!EducationVideo.isValidVideoUrl(v.trim())) return 'URL tidak valid.';
        return null;
      },
    );
  }
}
