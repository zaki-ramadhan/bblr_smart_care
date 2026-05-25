import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../data/models/education_video.dart';

class CloudinaryService {
  static const _cloudName = 'dcgexsimt';
  static const _uploadPreset = 'bblr_videos';
  static const _folder = 'bblr/videos';
  static const _uploadUrl =
      'https://api.cloudinary.com/v1_1/$_cloudName/video/upload';

  /// Upload file ke Cloudinary.
  /// [category] dipakai sebagai prefix nama file agar terorganisir per kategori.
  Future<String> uploadFile(File file, {String category = 'umum'}) async {
    final filename = file.path.split(Platform.pathSeparator).last;
    if (!EducationVideo.isValidExtension(filename)) {
      throw CloudinaryException(
        'Format file tidak didukung. Gunakan: ${EducationVideo.allowedExtensions.join(', ')}',
      );
    }

    final slug = _slugify(category);
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final publicId = '$_folder/${slug}_$timestamp';

    final request = http.MultipartRequest('POST', Uri.parse(_uploadUrl))
      ..fields['upload_preset'] = _uploadPreset
      ..fields['public_id'] = publicId
      ..files.add(await http.MultipartFile.fromPath('file', file.path));

    final streamedResponse = await request.send().timeout(
      const Duration(minutes: 5),
      onTimeout: () =>
          throw CloudinaryException('Upload timeout. Periksa koneksi internet Anda.'),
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

  String validateAndNormalizeUrl(String url) {
    final trimmed = url.trim();
    if (!EducationVideo.isValidVideoUrl(trimmed)) {
      throw CloudinaryException(
        'URL tidak valid. Pastikan URL diakhiri dengan ekstensi video (${EducationVideo.allowedExtensions.join(', ')}) atau merupakan URL Cloudinary yang valid.',
      );
    }
    return trimmed;
  }

  /// Konversi nama kategori ke slug aman untuk nama file.
  /// Contoh: "Kangaroo Mother Care (KMC)" → "kangaroo_mother_care_kmc"
  static String _slugify(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .trim()
        .replaceAll(RegExp(r'\s+'), '_');
  }
}

class CloudinaryException implements Exception {
  const CloudinaryException(this.message);
  final String message;

  @override
  String toString() => message;
}
