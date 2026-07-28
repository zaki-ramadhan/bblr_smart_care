import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/alert_item.dart';
import '../models/baby_profile.dart';
import '../models/care_notification.dart';
import '../models/reminder_setting.dart';
import '../models/weight_entry.dart';
import 'care_repository.dart';

class FirebaseCareRepository implements CareRepository {
  FirebaseCareRepository({
    required FirebaseFirestore firestore,
    required this.babyId,
  }) : _firestore = firestore;

  final FirebaseFirestore _firestore;
  final String babyId;

  DocumentReference<Map<String, dynamic>> get _babyRef =>
      _firestore.collection('babies').doc(babyId);

  CollectionReference<Map<String, dynamic>> get _weightEntriesRef =>
      _babyRef.collection('weight_entries');

  DocumentReference<Map<String, dynamic>> get _reminderRef =>
      _babyRef.collection('reminder_settings').doc('daily');

  CollectionReference<Map<String, dynamic>> get _alertsRef =>
      _babyRef.collection('alerts');

  CollectionReference<Map<String, dynamic>> get _notificationsRef =>
      _babyRef.collection('notification_inbox');

  @override
  Future<void> addNotification(CareNotification notification) {
    return _notificationsRef.doc(notification.id).set({
      'title': notification.title,
      'message': notification.message,
      'createdAt': Timestamp.fromDate(notification.createdAt),
      'channel': notification.channel.name,
      'unread': notification.unread,
      'babyId': babyId,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<List<AlertItem>> getAlerts() async {
    final snapshot = await _alertsRef
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs.map(_alertFromDocument).toList();
  }

  @override
  Future<BabyProfile> getBabyProfile() async {
    final snapshot = await _babyRef.get();
    if (!snapshot.exists) {
      return const BabyProfile.empty();
    }

    final data = snapshot.data()!;
    return BabyProfile(
      id: snapshot.id,
      name: data['name'] as String? ?? '',
      ageDays: data['ageDays'] as int? ?? 0,
      categoryLabel: data['categoryLabel'] as String? ?? 'BBLR',
      targetMinGainGram: data['targetMinGainGram'] as int? ?? 20,
      targetMaxGainGram: data['targetMaxGainGram'] as int? ?? 30,
    );
  }

  @override
  Future<List<CareNotification>> getNotifications() async {
    final snapshot = await _notificationsRef
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs.map(_notificationFromDocument).toList();
  }

  @override
  Future<ReminderSetting> getReminderSetting() async {
    final snapshot = await _reminderRef.get();
    if (!snapshot.exists) {
      return const ReminderSetting.empty();
    }

    final data = snapshot.data()!;
    return ReminderSetting(
      hour: data['hour'] as int? ?? 8,
      minute: data['minute'] as int? ?? 0,
      timezone: data['timezone'] as String? ?? 'Asia/Jakarta',
      enabled: data['enabled'] as bool? ?? true,
    );
  }

  @override
  Future<List<WeightEntry>> getWeightEntries() async {
    final snapshot = await _weightEntriesRef.orderBy('measuredAt').get();
    return snapshot.docs.map(_weightEntryFromDocument).toList();
  }

  @override
  Future<void> markAlertResolved(String alertId) async {
    await _alertsRef.doc(alertId).update({
      'resolved': true,
      'resolvedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> markAllNotificationsRead() async {
    final unreadSnapshot = await _notificationsRef
        .where('unread', isEqualTo: true)
        .get();
    if (unreadSnapshot.docs.isEmpty) {
      return;
    }

    final batch = _firestore.batch();
    for (final doc in unreadSnapshot.docs) {
      batch.update(doc.reference, {
        'unread': false,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  @override
  Future<void> saveBabyProfile(BabyProfile profile) async {
    await _babyRef.set({
      'name': profile.name,
      'ageDays': profile.ageDays,
      'categoryLabel': profile.categoryLabel,
      'targetMinGainGram': profile.targetMinGainGram,
      'targetMaxGainGram': profile.targetMaxGainGram,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> saveAlert(AlertItem alert) async {
    await _alertsRef.doc(alert.id).set({
      'title': alert.title,
      'message': alert.message,
      'severity': alert.severity.name,
      'resolved': alert.resolved,
      'createdAt': Timestamp.fromDate(alert.createdAt),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> saveReminderSetting(ReminderSetting setting) async {
    await _reminderRef.set({
      'hour': setting.hour,
      'minute': setting.minute,
      'timezone': setting.timezone,
      'enabled': setting.enabled,
      'repeatDaily': true,
      'babyId': babyId,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> saveWeightEntry(WeightEntry entry) async {
    await _weightEntriesRef.doc(entry.id).set({
      'babyId': babyId,
      'measuredAt': Timestamp.fromDate(entry.measuredAt),
      'weightGram': entry.weightGram,
      'note': entry.note,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> updateWeightEntry(WeightEntry entry) async {
    await _weightEntriesRef.doc(entry.id).update({
      'measuredAt': Timestamp.fromDate(entry.measuredAt),
      'weightGram': entry.weightGram,
      'note': entry.note,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> deleteWeightEntry(String entryId) async {
    await _weightEntriesRef.doc(entryId).delete();
  }

  AlertItem _alertFromDocument(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return AlertItem(
      id: doc.id,
      title: data['title'] as String? ?? '',
      message: data['message'] as String? ?? '',
      severity: _severityFromString(data['severity'] as String?),
      createdAt: _timestampToDateTime(data['createdAt']),
      resolved: data['resolved'] as bool? ?? false,
    );
  }

  CareNotification _notificationFromDocument(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return CareNotification(
      id: doc.id,
      title: data['title'] as String? ?? '',
      message: data['message'] as String? ?? '',
      createdAt: _timestampToDateTime(data['createdAt']),
      channel: _channelFromString(data['channel'] as String?),
      unread: data['unread'] as bool? ?? true,
    );
  }

  WeightEntry _weightEntryFromDocument(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return WeightEntry(
      id: doc.id,
      measuredAt: _timestampToDateTime(data['measuredAt']),
      weightGram: data['weightGram'] as int? ?? 0,
      note: data['note'] as String? ?? '',
    );
  }

  DateTime _timestampToDateTime(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  AlertSeverity _severityFromString(String? value) {
    return switch (value) {
      'high' => AlertSeverity.high,
      'medium' => AlertSeverity.medium,
      _ => AlertSeverity.low,
    };
  }

  NotificationChannel _channelFromString(String? value) {
    return switch (value) {
      'push' => NotificationChannel.push,
      'localReminder' => NotificationChannel.localReminder,
      _ => NotificationChannel.inApp,
    };
  }
}
