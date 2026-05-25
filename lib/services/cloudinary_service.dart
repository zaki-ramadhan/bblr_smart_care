import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models/education_video.dart';

class CloudinaryService {
  static const _cloudName = 'dcgexsimt';
  static const _uploadPreset = 'bblr_videos';
  static const _folder = 'bblr/videos';
  static const _uploadUrl =
      'https://api.cloudinary.com/v1_1/$_cloudName/video/upload';

  static const _cachePrefix = 'cloudinary_url_';

  /// Upload file lokal ke Cloudinary. Returns secure_url.
  Future<String> uploadFile(File file) async {
    final filename = file.path.split(Platform.pathSeparator).last;
    if (!EducationVideo.isValidExtension(filename)) {
      throw CloudinaryException(
        'Format file tidak didukung. Gunakan: ${EducationVideo.allowedExtensions.join(', ')}',
      );
    }

    final request = http.MultipartRequest('POST', Uri.parse(_uploadUrl))
      ..fields['upload_preset'] = _uploadPreset
      ..fields['folder'] = _folder
      ..files.add(await http.MultipartFile.fromPath('file', file.path));

    final streamedResponse = await request.send().timeout(
      const Duration(minutes: 5),
      onTimeout: () => throw CloudinaryException('Upload timeout. Periksa koneksi internet Anda.'),
    );
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode != 200) {
      throw CloudinaryException('Upload gagal (${response.statusCode}). Coba lagi.');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final url = data['secure_url'] as String?;
    if (url == null || url.isEmpty) {
      throw CloudinaryException('Upload berhasil tapi URL tidak diterima.');
    }
    return url;
  }

  /// Validasi URL eksternal — harus berakhir dengan ekstensi video yang valid.
  String validateAndNormalizeUrl(String url) {
    final trimmed = url.trim();
    if (!EducationVideo.isValidVideoUrl(trimmed)) {
      throw CloudinaryException(
        'URL tidak valid. Pastikan URL diakhiri dengan ekstensi video (${EducationVideo.allowedExtensions.join(', ')}).',
      );
    }
    return trimmed;
  }

  /// Cache URL yang sudah divalidasi agar tidak perlu re-validasi.
  Future<void> cacheUrl(String key, String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_cachePrefix$key', url);
  }

  Future<String?> getCachedUrl(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('$_cachePrefix$key');
  }

  Future<void> clearCache(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_cachePrefix$key');
  }
}

class CloudinaryException implements Exception {
  const CloudinaryException(this.message);
  final String message;

  @override
  String toString() => message;
}
