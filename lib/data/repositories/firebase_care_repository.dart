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

  @override
  Future<void> addNotification(CareNotification notification) {
    return _firestore
        .collection('notification_inbox')
        .doc(notification.id)
        .set({
          'title': notification.title,
          'message': notification.message,
          'createdAt': Timestamp.fromDate(notification.createdAt),
          'channel': notification.channel.name,
          'unread': notification.unread,
          'babyId': babyId,
        });
  }

  @override
  Future<List<AlertItem>> getAlerts() async {
    throw UnimplementedError(
      'Wire alert query after Firebase project is configured.',
    );
  }

  @override
  Future<BabyProfile> getBabyProfile() async {
    throw UnimplementedError(
      'Wire baby profile query after Firebase project is configured.',
    );
  }

  @override
  Future<List<CareNotification>> getNotifications() async {
    throw UnimplementedError(
      'Wire notification query after Firebase project is configured.',
    );
  }

  @override
  Future<ReminderSetting> getReminderSetting() async {
    throw UnimplementedError(
      'Wire reminder query after Firebase project is configured.',
    );
  }

  @override
  Future<List<WeightEntry>> getWeightEntries() async {
    throw UnimplementedError(
      'Wire weight entry query after Firebase project is configured.',
    );
  }

  @override
  Future<void> markAlertResolved(String alertId) async {
    await _firestore.collection('alerts').doc(alertId).update({
      'resolved': true,
    });
  }

  @override
  Future<void> markAllNotificationsRead() async {
    throw UnimplementedError(
      'Wire bulk notification update after Firebase project is configured.',
    );
  }

  @override
  Future<void> saveReminderSetting(ReminderSetting setting) async {
    await _firestore.collection('reminder_settings').doc(babyId).set({
      'hour': setting.hour,
      'minute': setting.minute,
      'timezone': setting.timezone,
      'enabled': setting.enabled,
      'babyId': babyId,
    });
  }

  @override
  Future<void> saveWeightEntry(WeightEntry entry) async {
    await _firestore.collection('weight_entries').doc(entry.id).set({
      'babyId': babyId,
      'measuredAt': Timestamp.fromDate(entry.measuredAt),
      'weightGram': entry.weightGram,
      'note': entry.note,
    });
  }
}
