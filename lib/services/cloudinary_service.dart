import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../data/models/consultation_report.dart';
import '../data/models/education_video.dart';

class CloudinaryService {
  static const _cloudName = 'dcgexslmt';

  static const _videoPreset = 'bblr_videos';
  static const _videoUploadUrl =
      'https://api.cloudinary.com/v1_1/$_cloudName/video/upload';

  static const _imagePreset = 'bblr_consultation_proof_images';
  static const _imageUploadUrl =
      'https://api.cloudinary.com/v1_1/$_cloudName/image/upload';
  static String optimizeImageUrl(String url, {int width = 640}) {
    final trimmed = url.trim();
    const marker = '/upload/';
    final markerIndex = trimmed.indexOf(marker);
    if (markerIndex == -1) return trimmed;
    if (!trimmed.contains('res.cloudinary.com/')) return trimmed;

    final prefix = trimmed.substring(0, markerIndex + marker.length);
    final suffix = trimmed.substring(markerIndex + marker.length);

    final hasTransformation = suffix.startsWith('f_') ||
        suffix.startsWith('q_') ||
        suffix.startsWith('c_') ||
        suffix.startsWith('w_') ||
        suffix.startsWith('h_');
    if (hasTransformation) return trimmed;

    final safeWidth = width < 120 ? 120 : width;
    const transformation = 'f_auto,q_auto:eco,c_limit';
    return '$prefix$transformation,w_$safeWidth/$suffix';
  }


  Future<String> uploadFile(File file, {String category = 'umum'}) async {
    final filename = file.path.split(Platform.pathSeparator).last;
    if (!EducationVideo.isValidExtension(filename)) {
      throw const VideoUploadException(
        'Format file tidak didukung. Gunakan format mp4, mov, m4v, atau webm.',
      );
    }

    final slug = _slugify(category);
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final publicId = '${slug}_$timestamp';

    final http.StreamedResponse streamedResponse;
    try {
      final request = http.MultipartRequest('POST', Uri.parse(_videoUploadUrl))
        ..fields['upload_preset'] = _videoPreset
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

    return _parseSecureUrl(await http.Response.fromStream(streamedResponse));
  }


  Future<String> uploadImage(File file) async {
    final filename = file.path.split(Platform.pathSeparator).last;
    if (!ConsultationReport.isValidImageExtension(filename)) {
      throw ImageUploadException(
        'Format foto tidak didukung. Gunakan: ${ConsultationReport.allowedImageExtensions.join(', ')}.',
      );
    }

    final size = await file.length();
    if (size > ConsultationReport.maxImageSizeBytes) {
      throw const ImageUploadException(
        'Ukuran foto melebihi 5 MB. Kompres foto terlebih dahulu.',
      );
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final publicId = 'bblr/consultation_proof_images/proof_$timestamp';

    final http.StreamedResponse streamedResponse;
    try {
      final request = http.MultipartRequest('POST', Uri.parse(_imageUploadUrl))
        ..fields['upload_preset'] = _imagePreset
        ..fields['public_id'] = publicId
        ..files.add(await http.MultipartFile.fromPath('file', file.path));

      streamedResponse = await request.send().timeout(
        const Duration(minutes: 3),
        onTimeout: () => throw const ImageUploadException(
          'Waktu upload habis. Periksa koneksi internet Anda dan coba lagi.',
        ),
      );
    } on ImageUploadException {
      rethrow;
    } catch (_) {
      throw const ImageUploadException(
        'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
      );
    }

    return _parseSecureUrl(await http.Response.fromStream(streamedResponse));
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

  String _parseSecureUrl(http.Response response) {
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
        'Upload selesai tapi file tidak dapat disimpan. Coba lagi.',
      );
    }
    return url;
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

class ImageUploadException implements Exception {
  const ImageUploadException(this.message);
  final String message;
  @override
  String toString() => message;
}
