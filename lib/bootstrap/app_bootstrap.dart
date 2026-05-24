import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../data/repositories/care_repository.dart';
import '../data/repositories/dummy_care_repository.dart';
import '../data/repositories/firebase_care_repository.dart';
import '../services/notification/app_notification_service.dart';
import '../services/notification/local_notification_service.dart';
import 'app_seeder.dart';

class AppBootstrap {
  const AppBootstrap({
    required this.repository,
    required this.notificationService,
  });

  const AppBootstrap.local()
    : repository = const DummyCareRepository(),
      notificationService = const LocalNotificationService();

  static Future<AppBootstrap> create() async {
    const notificationService = LocalNotificationService();
    final repository = await _resolveRepository();
    return AppBootstrap(
      repository: repository,
      notificationService: notificationService,
    );
  }

  final CareRepository repository;
  final AppNotificationService notificationService;

  static Future<CareRepository> _resolveRepository() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }

      final firestore = FirebaseFirestore.instance;
      await AppSeeder.runIfNeeded(firestore, _defaultBabyId);

      return FirebaseCareRepository(
        firestore: firestore,
        babyId: _defaultBabyId,
      );
    } catch (error, stackTrace) {
      debugPrint('AppBootstrap Firebase fallback to empty: $error');
      debugPrintStack(stackTrace: stackTrace);
      return const DummyCareRepository();
    }
  }

  static const _defaultBabyId = String.fromEnvironment(
    'BBLR_BABY_ID',
    defaultValue: 'baby-001',
  );
}
