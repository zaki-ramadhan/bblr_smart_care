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
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: previewLoading ? null : onPreview,
            icon: previewLoading
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.play_arrow_rounded, size: 18),
            label: Text(previewLoading ? 'Memuat...' : 'Preview Video'),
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
          const SizedBox(height: 4),
          Text(
            'Format: ${EducationVideo.allowedExtensions.join(', ')}. Video akan diproses dan disimpan ke server.',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: AppColors.textMuted),
          ),
        ],
      ],
    );
  }
}

class _UrlField extends StatefulWidget {
  const _UrlField({required this.controller, this.validationError});
  final TextEditingController controller;
  final String? validationError;

  @override
  State<_UrlField> createState() => _UrlFieldState();
}

class _UrlFieldState extends State<_UrlField> {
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
    return TextFormField(
      controller: widget.controller,
      keyboardType: TextInputType.url,
      decoration: educationInputDeco(
        'https://example.com/video.mp4',
        helperText:
            'Ekstensi yang didukung: ${EducationVideo.allowedExtensions.join(', ')}',
        errorText: widget.validationError,
      ).copyWith(
        suffixIcon: widget.controller.text.isNotEmpty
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
