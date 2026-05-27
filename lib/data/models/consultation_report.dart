class ConsultationReport {
  const ConsultationReport({
    required this.id,
    required this.babyId,
    required this.userId,
    required this.userName,
    required this.babyName,
    required this.consultDate,
    required this.topic,
    required this.createdAt,
    this.notes = '',
    this.photoUrls = const [],
  });

  final String id;
  final String babyId;
  final String userId;
  final String userName;
  final String babyName;
  final DateTime consultDate;
  final String topic;
  final String notes;
  final List<String> photoUrls;
  final DateTime createdAt;

  static const int maxPhotos = 3;
  static const int minTopicLength = 10;
  static const List<String> allowedImageExtensions = ['jpg', 'jpeg', 'png', 'webp'];
  static const int maxImageSizeBytes = 5 * 1024 * 1024; // 5 MB

  static bool isValidImageExtension(String filename) {
    final ext = filename.split('.').last.toLowerCase();
    return allowedImageExtensions.contains(ext);
  }
}
