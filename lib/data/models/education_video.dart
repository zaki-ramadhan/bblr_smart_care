class EducationVideo {
  const EducationVideo({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.videoUrl,
    required this.createdAt,
    this.thumbnailUrl = '',
    this.durationSeconds = 0,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final String videoUrl;
  final String thumbnailUrl;
  final int durationSeconds;
  final DateTime createdAt;

  static const List<String> categories = [
    'Pemberian ASI',
    'Kangaroo Mother Care (KMC)',
    'Tanda Bahaya Bayi',
    'Jadwal Kontrol Rutin',
    'Perawatan di Rumah',
    'Monitoring Berat Badan',
    'Menjaga Suhu Tubuh',
    'Pemantauan Kondisi Bayi',
  ];

  static const List<String> allowedExtensions = ['mp4', 'mov', 'avi', 'mkv', 'webm'];

  static bool isValidVideoUrl(String url) {
    if (url.isEmpty) return false;
    final lower = url.toLowerCase();
    // Accept direct extension URLs
    if (allowedExtensions.any((ext) => lower.endsWith('.$ext'))) return true;
    // Accept Cloudinary URLs (uploaded files don't always have an extension suffix)
    if (lower.contains('res.cloudinary.com') && lower.contains('/video/upload/')) return true;
    return false;
  }

  static bool isValidExtension(String filename) {
    final lower = filename.toLowerCase();
    return allowedExtensions.any((ext) => lower.endsWith('.$ext'));
  }

  EducationVideo copyWith({
    String? title,
    String? description,
    String? category,
    String? videoUrl,
    String? thumbnailUrl,
    int? durationSeconds,
  }) {
    return EducationVideo(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      videoUrl: videoUrl ?? this.videoUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      createdAt: createdAt,
    );
  }
}
