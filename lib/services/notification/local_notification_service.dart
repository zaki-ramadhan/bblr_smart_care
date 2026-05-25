import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../data/models/reminder_setting.dart';
import 'app_notification_service.dart';

class LocalNotificationService implements AppNotificationService {
  const LocalNotificationService();

  static const _notificationId = 2001;

  FlutterLocalNotificationsPlugin get _plugin =>
      _instance ??= FlutterLocalNotificationsPlugin();

  static FlutterLocalNotificationsPlugin? _instance;
  static bool _initialized = false;

  @override
  Future<void> cancelDailyReminder() async {
    if (!_initialized) {
      return;
    }

    try {
      await _plugin.cancel(id: _notificationId);
    } catch (error, stackTrace) {
      _logError('cancelDailyReminder', error, stackTrace);
    }
  }

  @override
  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    try {
      tz_data.initializeTimeZones();
      final timezoneInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezoneInfo.identifier));

      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        ),
      );

      await _plugin.initialize(settings: settings);
      _initialized = true;
    } on MissingPluginException {
      _initialized = false;
    } catch (error, stackTrace) {
      _logError('initialize', error, stackTrace);
      _initialized = false;
    }
  }

  @override
  Future<void> requestPermissions() async {
    if (!_initialized) {
      return;
    }

    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestExactAlarmsPermission();
      await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    } catch (error, stackTrace) {
      _logError('requestPermissions', error, stackTrace);
    }
  }

  @override
  Future<void> scheduleDailyReminder(ReminderSetting setting) async {
    if (!_initialized) {
      return;
    }

    final location = tz.getLocation(setting.timezone);
    final now = tz.TZDateTime.now(location);

    var scheduled = tz.TZDateTime(
      location,
      now.year,
      now.month,
      now.day,
      setting.hour,
      setting.minute,
    );

    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    try {
      await _plugin.zonedSchedule(
        id: _notificationId,
        title: 'Waktu timbang bayi',
        body: 'Jangan lupa catat berat badan bayi minggu ini.',
        scheduledDate: scheduled,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'daily_reminder_channel',
            'Daily Reminders',
            channelDescription: 'Pengingat timbang mingguan bayi BBLR',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (error, stackTrace) {
      _logError('scheduleDailyReminder', error, stackTrace);
    }
  }

  void _logError(String method, Object error, StackTrace stackTrace) {
    debugPrint('LocalNotificationService.$method failed: $error');
    debugPrintStack(stackTrace: stackTrace);
  }
}
