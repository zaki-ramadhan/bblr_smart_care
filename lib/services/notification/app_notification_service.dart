import '../../data/models/reminder_setting.dart';
import '../../data/models/care_notification.dart';

abstract class AppNotificationService {
  const AppNotificationService();

  Future<void> initialize();

  Future<void> initializeRemoteMessaging();

  Future<void> requestPermissions();

  Future<void> scheduleDailyReminder(ReminderSetting setting);

  Future<void> cancelDailyReminder();

  Future<void> showInstantNotification({
    required String title,
    required String body,
    required NotificationChannel channel,
  });

  Future<void> bindCurrentUser({required String userId, String? babyId});

  Future<void> unbindCurrentUser();
}
