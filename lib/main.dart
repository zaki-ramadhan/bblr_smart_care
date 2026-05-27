import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'app.dart';
import 'bootstrap/app_bootstrap.dart';
import 'data/models/care_notification.dart';
import 'firebase_options.dart';
import 'services/notification/local_notification_service.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  const notificationService = LocalNotificationService();
  await notificationService.initialize();
  await notificationService.showInstantNotification(
    title: message.notification?.title ?? 'Notifikasi Baru',
    body: message.notification?.body ?? 'Ada update terbaru untuk Anda.',
    channel: NotificationChannel.push,
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
  );
  final bootstrap = await AppBootstrap.create();
  runApp(BblrSmartCareApp(bootstrap: bootstrap));
}
