import '../dummy/dummy_data.dart';
import '../models/alert_item.dart';
import '../models/baby_profile.dart';
import '../models/care_notification.dart';
import '../models/reminder_setting.dart';
import '../models/weight_entry.dart';
import 'care_repository.dart';

class DummyCareRepository implements CareRepository {
  const DummyCareRepository();

  static final List<WeightEntry> _entries = [...DummyData.weightEntries];
  static ReminderSetting _reminder = DummyData.reminder;
  static final List<AlertItem> _alerts = [...DummyData.alerts];
  static final List<CareNotification> _notifications = [
    ...DummyData.notifications,
  ];

  @override
  Future<void> addNotification(CareNotification notification) async {
    _notifications.insert(0, notification);
  }

  @override
  Future<List<AlertItem>> getAlerts() async {
    return [..._alerts]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<BabyProfile> getBabyProfile() async => DummyData.baby;

  @override
  Future<List<CareNotification>> getNotifications() async {
    return [..._notifications]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<ReminderSetting> getReminderSetting() async => _reminder;

  @override
  Future<List<WeightEntry>> getWeightEntries() async {
    return [..._entries]..sort((a, b) => a.measuredAt.compareTo(b.measuredAt));
  }

  @override
  Future<void> markAlertResolved(String alertId) async {
    final index = _alerts.indexWhere((item) => item.id == alertId);
    if (index == -1) {
      return;
    }
    _alerts[index] = _alerts[index].copyWith(resolved: true);
  }

  @override
  Future<void> markAllNotificationsRead() async {
    for (var index = 0; index < _notifications.length; index++) {
      _notifications[index] = _notifications[index].copyWith(unread: false);
    }
  }

  @override
  Future<void> saveReminderSetting(ReminderSetting setting) async {
    _reminder = setting;
  }

  @override
  Future<void> saveBabyProfile(BabyProfile profile) async {
  }

  @override
  Future<void> saveAlert(AlertItem alert) async {
    _alerts.add(alert);
  }

  @override
  Future<void> saveWeightEntry(WeightEntry entry) async {
    _entries.add(entry);
  }

  @override
  Future<void> updateWeightEntry(WeightEntry entry) async {
    final index = _entries.indexWhere((e) => e.id == entry.id);
    if (index != -1) {
      _entries[index] = entry;
    }
  }

  @override
  Future<void> deleteWeightEntry(String entryId) async {
    _entries.removeWhere((e) => e.id == entryId);
  }
}
