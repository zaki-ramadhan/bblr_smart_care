import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../../data/models/care_notification.dart';
import '../../data/models/reminder_setting.dart';
import 'android_device_token_service.dart';
import 'app_notification_service.dart';

class LocalNotificationService implements AppNotificationService {
  const LocalNotificationService();

  static const _notificationId = 2001;
  static const _dailyReminderChannel = AndroidNotificationChannel(
    'daily_reminder_channel',
    'Pengingat Harian',
    description: 'Notifikasi rutin untuk pemantauan berat badan bayi',
    importance: Importance.high,
  );
  static const _pushUpdatesChannel = AndroidNotificationChannel(
    'push_updates_channel',
    'Pembaruan Informasi',
    description: 'Notifikasi pembaruan data dan informasi penting',
    importance: Importance.high,
  );
  static const _inAppUpdatesChannel = AndroidNotificationChannel(
    'in_app_updates_channel',
    'Aktivitas Aplikasi',
    description: 'Notifikasi interaksi saat aplikasi sedang digunakan',
    importance: Importance.high,
  );

  FlutterLocalNotificationsPlugin get _plugin =>
      _instance ??= FlutterLocalNotificationsPlugin();
  AndroidDeviceTokenService get _deviceTokenService =>
      _tokenService ??= const AndroidDeviceTokenService();

  static FlutterLocalNotificationsPlugin? _instance;
  static AndroidDeviceTokenService? _tokenService;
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
        NotificationChannel.localReminder => (channel: _dailyReminderChannel),
        NotificationChannel.push => (channel: _pushUpdatesChannel),
        NotificationChannel.inApp => (channel: _inAppUpdatesChannel),
      };

      await _plugin.show(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channelConfig.channel.id,
            channelConfig.channel.name,
            channelDescription: channelConfig.channel.description,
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
      try {
        final timezoneInfo = await FlutterTimezone.getLocalTimezone();
        final timezoneName = timezoneInfo.identifier;
        if (tz.timeZoneDatabase.locations.containsKey(timezoneName)) {
          tz.setLocalLocation(tz.getLocation(timezoneName));
        }
      } catch (e) {
        debugPrint('LocalNotificationService: Could not get local timezone, falling back to UTC/local: $e');
      }

      const settings = InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        ),
      );

      await _plugin.initialize(settings: settings);
      await _createAndroidChannels();
      _initialized = true;
    } on MissingPluginException {
      _initialized = false;
    } catch (error, stackTrace) {
      _logError('initialize', error, stackTrace);
      _initialized = false;
    }
  }

  @override
  Future<void> initializeRemoteMessaging() async {
    await _bindFirebaseMessaging();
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

    // Jika waktu yang dipilih kurang dari 2 menit dari sekarang, 
    // undur ke hari berikutnya untuk mencegah error penjadwalan sistem 
    // atau notifikasi yang langsung muncul mengagetkan user.
    if (scheduled.isBefore(now.add(const Duration(minutes: 2)))) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    try {
      await _plugin.zonedSchedule(
        id: _notificationId,
        title: 'Waktu Pemantauan Si Kecil ⚖️',
        body: 'Halo Bunda, sudahkah si kecil ditimbang hari ini? Yuk, catat hasilnya sekarang untuk memantau tumbuh kembangnya.',
        scheduledDate: scheduled,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'daily_reminder_channel',
            'Pengingat Harian',
            channelDescription: 'Notifikasi rutin untuk pemantauan berat badan bayi',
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

  @override
  Future<void> bindCurrentUser({required String userId, String? babyId}) async {
    try {
      await _deviceTokenService.bindCurrentUser(userId: userId, babyId: babyId);
    } catch (error, stackTrace) {
      _logError('bindCurrentUser', error, stackTrace);
    }
  }

  @override
  Future<void> unbindCurrentUser() async {
    try {
      await _deviceTokenService.unbindCurrentUser();
    } catch (error, stackTrace) {
      _logError('unbindCurrentUser', error, stackTrace);
    }
  }

  void _logError(String method, Object error, StackTrace stackTrace) {
    debugPrint('LocalNotificationService.$method failed: $error');
    debugPrintStack(stackTrace: stackTrace);
  }

  Future<void> _createAndroidChannels() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_dailyReminderChannel);
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_pushUpdatesChannel);
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_inAppUpdatesChannel);
  }

  Future<void> _bindFirebaseMessaging() async {
    if (_firebaseMessagingBound) return;
    _firebaseMessagingBound = true;

    // Handle when app is in foreground
    FirebaseMessaging.onMessage.listen((message) async {
      final payload = _extractRemotePayload(message);
      if (payload == null) {
        return;
      }

      await showInstantNotification(
        title: payload.title,
        body: payload.body,
        channel: NotificationChannel.push,
      );
    });

    // Handle when app is in background but still in memory
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      final payload = _extractRemotePayload(message);
      if (payload == null) {
        return;
      }
      debugPrint('Push opened app: ${payload.title} - ${payload.body}');
    });

    // Handle when app is terminated and opened from notification
    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      final payload = _extractRemotePayload(initialMessage);
      if (payload != null) {
        debugPrint('App launched from termination via push: ${payload.title}');
      }
    }

    // Set foreground notification presentation options
    await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  Future<void> showBackgroundPushNotification(RemoteMessage message) async {
    final shouldDisplayLocal = message.notification == null;
    final payload = _extractRemotePayload(message);
    if (!shouldDisplayLocal || payload == null) {
      return;
    }

    await showInstantNotification(
      title: payload.title,
      body: payload.body,
      channel: NotificationChannel.push,
    );
  }

  _RemotePayload? _extractRemotePayload(RemoteMessage message) {
    final title =
        message.notification?.title ??
        (message.data['title'] as String?) ??
        (message.data['notificationTitle'] as String?);
    final body =
        message.notification?.body ??
        (message.data['body'] as String?) ??
        (message.data['notificationBody'] as String?);

    if (title == null || title.trim().isEmpty) {
      return null;
    }

    return _RemotePayload(
      title: title.trim(),
      body: (body == null || body.trim().isEmpty)
          ? 'Halo Bunda, ada informasi penting untuk Anda di BBLR Smart Care. Yuk, cek sekarang!'
          : body.trim(),
    );
  }
}

class _RemotePayload {
  const _RemotePayload({required this.title, required this.body});

  final String title;
  final String body;
}
