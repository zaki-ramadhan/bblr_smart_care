import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../../../core/theme/app_colors.dart';

/// Displays a video preview: loading, error, or the Chewie player.
class VideoPreviewWidget extends StatelessWidget {
  const VideoPreviewWidget({
    super.key,
    required this.loading,
    this.error,
    this.chewieController,
    this.vpController,
  });

  final bool loading;
  final String? error;
  final ChewieController? chewieController;
  final VideoPlayerController? vpController;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Container(
        height: 140,
        decoration: BoxDecoration(
          color: Colors.black12,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    if (error != null) {
      return Container(
        height: 100,
        decoration: BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(
          child: Text(error!,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
              textAlign: TextAlign.center),
        ),
      );
    }
    if (chewieController != null && vpController != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: AspectRatio(
          aspectRatio: vpController!.value.aspectRatio,
          child: Chewie(controller: chewieController!),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
