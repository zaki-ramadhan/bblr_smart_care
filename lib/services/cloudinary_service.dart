import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../data/models/education_video.dart';

class CloudinaryService {
  static const _cloudName = 'dcgexslmt';
  static const _uploadPreset = 'bblr_videos';
  static const _uploadUrl =
      'https://api.cloudinary.com/v1_1/$_cloudName/video/upload';

  Future<String> uploadFile(File file, {String category = 'umum'}) async {
    final filename = file.path.split(Platform.pathSeparator).last;
    if (!EducationVideo.isValidExtension(filename)) {
      throw const VideoUploadException(
        'Format file tidak didukung. Gunakan format mp4, mov, m4v, atau webm.',
      );
    }

    final slug = _slugify(category);
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    // public_id tanpa folder — folder sudah diatur di preset
    final publicId = '${slug}_$timestamp';

    final http.StreamedResponse streamedResponse;
    try {
      final request = http.MultipartRequest('POST', Uri.parse(_uploadUrl))
        ..fields['upload_preset'] = _uploadPreset
        ..fields['public_id'] = publicId
        ..files.add(await http.MultipartFile.fromPath('file', file.path));

      streamedResponse = await request.send().timeout(
        const Duration(minutes: 5),
        onTimeout: () => throw const VideoUploadException(
          'Waktu upload habis. Periksa koneksi internet Anda dan coba lagi.',
        ),
      );
    } on VideoUploadException {
      rethrow;
    } catch (_) {
      throw const VideoUploadException(
        'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
      );
    }

    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 401 || response.statusCode == 403) {
      throw const VideoUploadException(
        'Upload tidak diizinkan. Pastikan konfigurasi upload sudah benar di pengaturan.',
      );
    }

    if (response.statusCode != 200) {
      throw const VideoUploadException(
        'Upload gagal. Periksa koneksi internet Anda dan coba lagi.',
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final url = data['secure_url'] as String?;
    if (url == null || url.isEmpty) {
      throw const VideoUploadException(
        'Upload selesai tapi video tidak dapat disimpan. Coba lagi.',
      );
    }
    return url;
  }

  String validateAndNormalizeUrl(String url) {
    final trimmed = url.trim();
    if (!EducationVideo.isValidVideoUrl(trimmed)) {
      throw const VideoUploadException(
        'URL tidak valid. Pastikan URL mengarah langsung ke file video (mp4, mov, avi, mkv, atau webm).',
      );
    }
    return trimmed;
  }

  static String _slugify(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .trim()
        .replaceAll(RegExp(r'\s+'), '_');
  }
}

class VideoUploadException implements Exception {
  const VideoUploadException(this.message);
  final String message;

  @override
  String toString() => message;
}
