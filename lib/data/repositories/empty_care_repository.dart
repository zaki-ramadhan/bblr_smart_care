import '../models/alert_item.dart';
import '../models/baby_profile.dart';
import '../models/care_notification.dart';
import '../models/reminder_setting.dart';
import '../models/weight_entry.dart';
import 'care_repository.dart';

class EmptyCareRepository implements CareRepository {
  const EmptyCareRepository();

  @override
  Future<void> addNotification(CareNotification notification) async {}

  @override
  Future<List<AlertItem>> getAlerts() async => const [];

  @override
  Future<BabyProfile> getBabyProfile() async => const BabyProfile.empty();

  @override
  Future<List<CareNotification>> getNotifications() async => const [];

  @override
  Future<ReminderSetting> getReminderSetting() async =>
      const ReminderSetting.empty();

  @override
  Future<List<WeightEntry>> getWeightEntries() async => const [];

  @override
  Future<void> markAlertResolved(String alertId) async {}

  @override
  Future<void> markAllNotificationsRead() async {}

  @override
  Future<void> saveReminderSetting(ReminderSetting setting) async {}

  @override
  Future<void> saveBabyProfile(BabyProfile profile) async {}

  @override
  Future<void> saveAlert(AlertItem alert) async {}

  @override
  Future<void> saveWeightEntry(WeightEntry entry) async {}

  @override
  Future<void> updateWeightEntry(WeightEntry entry) async {}

  @override
  Future<void> deleteWeightEntry(String entryId) async {}
}
