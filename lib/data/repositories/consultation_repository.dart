import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/consultation_report.dart';

class ConsultationRepository {
  ConsultationRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  List<ConsultationReport>? _cache;
  DateTime? _cacheTime;
  List<ConsultationReport>? _mineCache;
  DateTime? _mineCacheTime;
  static const _cacheTtl = Duration(minutes: 10);

  bool get _isCacheValid =>
      _cache != null &&
      _cacheTime != null &&
      DateTime.now().difference(_cacheTime!) < _cacheTtl;
  bool get _isMineCacheValid =>
      _mineCache != null &&
      _mineCacheTime != null &&
      DateTime.now().difference(_mineCacheTime!) < _cacheTtl;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection('consultation_reports');

  Future<List<ConsultationReport>> getAll({bool forceRefresh = false}) async {
    if (!forceRefresh && _isCacheValid) return _cache!;
    final snap = await _col.orderBy('consultDate', descending: true).get();
    _cache = snap.docs.map(_fromDoc).toList();
    _cacheTime = DateTime.now();
    return _cache!;
  }

  Future<List<ConsultationReport>> getMine({bool forceRefresh = false}) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return [];
    if (!forceRefresh && _isMineCacheValid) return _mineCache!;
    try {
      final snap = await _col
          .where('userId', isEqualTo: uid)
          .orderBy('consultDate', descending: true)
          .get();
      _mineCache = snap.docs.map(_fromDoc).toList();
      _mineCacheTime = DateTime.now();
      return _mineCache!;
    } catch (_) {
      if (_mineCache != null) return _mineCache!;
      rethrow;
    }
  }

  Future<void> add(ConsultationReport report) async {
    await _col.doc(report.id).set(_toMap(report));
    _invalidate();
  }

  Future<void> delete(String id) async {
    await _col.doc(id).delete();
    _invalidate();
  }

  void _invalidate() {
    _cache = null;
    _cacheTime = null;
    _mineCache = null;
    _mineCacheTime = null;
  }

  Map<String, dynamic> _toMap(ConsultationReport r) => {
    'babyId': r.babyId,
    'userId': r.userId,
    'userName': r.userName,
    'babyName': r.babyName,
    'consultDate': Timestamp.fromDate(r.consultDate),
    'topic': r.topic,
    'notes': r.notes,
    'photoUrls': r.photoUrls,
    'createdAt': Timestamp.fromDate(r.createdAt),
    'updatedAt': FieldValue.serverTimestamp(),
  };

  ConsultationReport _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return ConsultationReport(
      id: doc.id,
      babyId: d['babyId'] as String? ?? '',
      userId: d['userId'] as String? ?? '',
      userName: d['userName'] as String? ?? '',
      babyName: d['babyName'] as String? ?? '',
      consultDate: (d['consultDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      topic: d['topic'] as String? ?? '',
      notes: d['notes'] as String? ?? '',
      photoUrls: List<String>.from(d['photoUrls'] as List? ?? []),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
