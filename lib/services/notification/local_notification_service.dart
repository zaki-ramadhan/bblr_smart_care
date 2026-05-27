import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../../data/models/care_notification.dart';

import '../../data/models/reminder_setting.dart';
import 'app_notification_service.dart';

class LocalNotificationService implements AppNotificationService {
  const LocalNotificationService();

  static const _notificationId = 2001;

  FlutterLocalNotificationsPlugin get _plugin =>
      _instance ??= FlutterLocalNotificationsPlugin();

  static FlutterLocalNotificationsPlugin? _instance;
  static bool _initialized = false;
  static bool _firebaseMessagingBound = false;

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
  Future<void> showInstantNotification({
    required String title,
    required String body,
    required NotificationChannel channel,
  }) async {
    if (!_initialized) {
      return;
    }
    try {
      final channelConfig = switch (channel) {
        NotificationChannel.localReminder => (
          id: 'daily_reminder_channel',
          name: 'Daily Reminders',
          description: 'Pengingat timbang mingguan bayi BBLR',
        ),
        NotificationChannel.push => (
          id: 'push_updates_channel',
          name: 'Push Updates',
          description: 'Notifikasi update dari server',
        ),
        NotificationChannel.inApp => (
          id: 'in_app_updates_channel',
          name: 'In App Updates',
          description: 'Notifikasi informasi aktivitas aplikasi',
        ),
      };

      await _plugin.show(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channelConfig.id,
            channelConfig.name,
            channelDescription: channelConfig.description,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
      );
    } catch (error, stackTrace) {
      _logError('showInstantNotification', error, stackTrace);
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
      final timezoneName = timezoneInfo.identifier;
      if (tz.timeZoneDatabase.locations.containsKey(timezoneName)) {
        tz.setLocalLocation(tz.getLocation(timezoneName));
      }

      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        ),
      );

      await _plugin.initialize(settings: settings);
      _bindFirebaseMessaging();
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
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
            alert: true,
            badge: true,
            sound: true,
          );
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

    final location = tz.timeZoneDatabase.locations.containsKey(setting.timezone)
        ? tz.getLocation(setting.timezone)
        : tz.local;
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

  void _bindFirebaseMessaging() {
    if (_firebaseMessagingBound) return;
    _firebaseMessagingBound = true;

    FirebaseMessaging.onMessage.listen((message) async {
      await showInstantNotification(
        title: message.notification?.title ?? 'Notifikasi Baru',
        body: message.notification?.body ?? 'Ada update terbaru untuk Anda.',
        channel: NotificationChannel.push,
      );
    });

    FirebaseMessaging.onMessageOpenedApp.listen((message) async {
      await showInstantNotification(
        title: message.notification?.title ?? 'Notifikasi Dibuka',
        body: message.notification?.body ?? 'Aplikasi dibuka dari notifikasi.',
        channel: NotificationChannel.push,
      );
    });
  }
}
