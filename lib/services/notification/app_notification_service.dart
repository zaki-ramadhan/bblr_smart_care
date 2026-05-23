import '../../data/models/reminder_setting.dart';

abstract class AppNotificationService {
  const AppNotificationService();

  Future<void> initialize();

  Future<void> requestPermissions();

  Future<void> scheduleDailyReminder(ReminderSetting setting);

  Future<void> cancelDailyReminder();
}
