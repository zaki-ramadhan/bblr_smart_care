import '../models/alert_item.dart';
import '../models/baby_profile.dart';
import '../models/care_notification.dart';
import '../models/reminder_setting.dart';
import '../models/weight_entry.dart';

abstract class CareRepository {
  const CareRepository();

  Future<BabyProfile> getBabyProfile();

  Future<List<WeightEntry>> getWeightEntries();

  Future<ReminderSetting> getReminderSetting();

  Future<List<AlertItem>> getAlerts();

  Future<List<CareNotification>> getNotifications();

  Future<void> saveWeightEntry(WeightEntry entry);

  Future<void> updateWeightEntry(WeightEntry entry);

  Future<void> deleteWeightEntry(String entryId);

  Future<void> saveBabyProfile(BabyProfile profile);

  Future<void> saveReminderSetting(ReminderSetting setting);

  Future<void> saveAlert(AlertItem alert);

  Future<void> markAlertResolved(String alertId);

  Future<void> addNotification(CareNotification notification);

  Future<void> markAllNotificationsRead();
}
