import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/education_video.dart';

class EducationRepository {
  EducationRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  // In-memory cache to avoid redundant Firestore reads
  List<EducationVideo>? _cache;
  DateTime? _cacheTime;
  static const _cacheTtl = Duration(minutes: 10);

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection('education_videos');

  bool get _isCacheValid =>
      _cache != null &&
      _cacheTime != null &&
      DateTime.now().difference(_cacheTime!) < _cacheTtl;

  Future<List<EducationVideo>> getVideos({bool forceRefresh = false}) async {
    if (!forceRefresh && _isCacheValid) return _cache!;

    final snapshot = await _col.orderBy('createdAt', descending: true).get();
    _cache = snapshot.docs.map(_fromDoc).toList();
    _cacheTime = DateTime.now();
    return _cache!;
  }

  Future<List<EducationVideo>> getVideosByCategory(String category) async {
    final all = await getVideos();
    return all.where((v) => v.category == category).toList();
  }

  Future<void> addVideo(EducationVideo video) async {
    await _col.doc(video.id).set(_toMap(video));
    _invalidateCache();
  }

  Future<void> updateVideo(EducationVideo video) async {
    await _col.doc(video.id).update({
      ..._toMap(video),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    _invalidateCache();
  }

  Future<void> deleteVideo(String id) async {
    await _col.doc(id).delete();
    _invalidateCache();
  }

  void _invalidateCache() {
    _cache = null;
    _cacheTime = null;
  }

  Map<String, dynamic> _toMap(EducationVideo v) => {
        'title': v.title,
        'description': v.description,
        'category': v.category,
        'videoUrl': v.videoUrl,
        'thumbnailUrl': v.thumbnailUrl,
        'durationSeconds': v.durationSeconds,
        'createdAt': Timestamp.fromDate(v.createdAt),
        'updatedAt': FieldValue.serverTimestamp(),
      };

  EducationVideo _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return EducationVideo(
      id: doc.id,
      title: d['title'] as String? ?? '',
      description: d['description'] as String? ?? '',
      category: d['category'] as String? ?? '',
      videoUrl: d['videoUrl'] as String? ?? '',
      thumbnailUrl: d['thumbnailUrl'] as String? ?? '',
      durationSeconds: d['durationSeconds'] as int? ?? 0,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
