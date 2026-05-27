import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/education_video.dart';
import '../../../../services/cloudinary_cache_manager.dart';

class EducationDetailPage extends StatefulWidget {
  const EducationDetailPage({super.key, required this.video});

  final EducationVideo video;

  @override
  State<EducationDetailPage> createState() => _EducationDetailPageState();
}

class _EducationDetailPageState extends State<EducationDetailPage> {
  VideoPlayerController? _vpController;
  ChewieController? _chewieController;
  bool _playerReady = false;
  String? _playerError;

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    final url = widget.video.videoUrl;
    if (url.isEmpty) {
      setState(() => _playerError = 'URL video tidak tersedia.');
      return;
    }
    try {
      final cachedFile = await CloudinaryCacheManager.getCachedFile(url);
      final vp = cachedFile != null
          ? VideoPlayerController.file(cachedFile)
          : VideoPlayerController.networkUrl(Uri.parse(url));
      await vp.initialize();
      if (cachedFile == null) {
        CloudinaryCacheManager.downloadAndCache(url).ignore();
      }
      final chewie = ChewieController(
        videoPlayerController: vp,
        autoPlay: false,
        looping: false,
        allowFullScreen: true,
        allowMuting: true,
        showControls: true,
        placeholder: Container(color: Colors.black),
        errorBuilder: (_, msg) => Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              msg,
              style: const TextStyle(color: Colors.white),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
      if (mounted) {
        setState(() {
          _vpController = vp;
          _chewieController = chewie;
          _playerReady = true;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _playerError =
              'Video gagal dimuat. Periksa koneksi internet atau format URL.',
        );
      }
    }
  }

  @override
  void dispose() {
    _chewieController?.dispose();
    _vpController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final video = widget.video;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [
          _buildPlayer(),

          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary100,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          video.category,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.primary700,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Text(
                    video.title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      height: 1.3,
                    ),
                  ),

                  if (video.description.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    const Divider(color: AppColors.border),
                    const SizedBox(height: 14),
                    const Text(
                      'Tentang Video',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      video.description,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.textSecondary,
                        height: 1.6,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayer() {
    Widget backBtn = SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.45),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.arrow_back_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      ),
    );

    if (_playerError != null) {
      return SizedBox(
        height: 260,
        child: Stack(
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: Colors.white38,
                      size: 48,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _playerError!,
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 15,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 14),
                    TextButton.icon(
                      onPressed: () {
                        setState(() => _playerError = null);
                        _initPlayer();
                      },
                      icon: const Icon(
                        Icons.refresh_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      label: const Text(
                        'Coba Lagi',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(top: 0, left: 0, child: backBtn),
          ],
        ),
      );
    }

    if (!_playerReady) {
      return SizedBox(
        height: 260,
        child: Stack(
          children: [
            const Center(child: CircularProgressIndicator(color: Colors.white)),
            Positioned(top: 0, left: 0, child: backBtn),
          ],
        ),
      );
    }

    return Stack(
      children: [
        AspectRatio(
          aspectRatio: _vpController!.value.aspectRatio,
          child: Chewie(controller: _chewieController!),
        ),
        Positioned(top: 0, left: 0, child: backBtn),
      ],
    );
  }
}
