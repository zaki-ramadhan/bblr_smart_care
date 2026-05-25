import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../data/models/education_video.dart';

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
      final vp = VideoPlayerController.networkUrl(Uri.parse(url));
      await vp.initialize();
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
            child: Text(msg,
                style: const TextStyle(color: Colors.white),
                textAlign: TextAlign.center),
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
    } catch (e) {
      if (mounted) {
        setState(() => _playerError =
            'Video gagal dimuat. Periksa koneksi internet atau format URL.');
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
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detail Edukasi'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: ListView(
        children: [
          _buildPlayer(),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary50,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.primary100),
                  ),
                  child: Text(video.category,
                      style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.primary700,
                          fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 10),
                Text(video.title,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700)),
                if (video.description.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(video.description,
                      style: const TextStyle(
                          color: AppColors.textSecondary, height: 1.5)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayer() {
    if (_playerError != null) {
      return Container(
        height: 220,
        color: Colors.black,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline_rounded,
                    color: Colors.white54, size: 40),
                const SizedBox(height: 8),
                Text(_playerError!,
                    style: const TextStyle(color: Colors.white70),
                    textAlign: TextAlign.center),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () {
                    setState(() => _playerError = null);
                    _initPlayer();
                  },
                  child: const Text('Coba Lagi',
                      style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (!_playerReady) {
      return Container(
        height: 220,
        color: Colors.black,
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    return AspectRatio(
      aspectRatio: _vpController!.value.aspectRatio,
      child: Chewie(controller: _chewieController!),
    );
  }
}
