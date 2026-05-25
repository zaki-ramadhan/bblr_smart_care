import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../data/repositories/care_repository.dart';
import '../data/repositories/dummy_care_repository.dart';
import '../data/repositories/firebase_care_repository.dart';
import '../services/notification/app_notification_service.dart';
import '../services/notification/local_notification_service.dart';

class AppBootstrap {
  const AppBootstrap({
    required this.repository,
    required this.notificationService,
    this.repositoryFactory,
  });

  const AppBootstrap.local()
    : repository = const DummyCareRepository(),
      notificationService = const LocalNotificationService(),
      repositoryFactory = null;

  static Future<AppBootstrap> create() async {
    const notificationService = LocalNotificationService();

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }

      final firestore = FirebaseFirestore.instance;

      CareRepository factory(String uid) => FirebaseCareRepository(
        firestore: firestore,
        babyId: 'baby-$uid',
      );

      final uid = FirebaseAuth.instance.currentUser?.uid;
      final repository = uid != null
          ? factory(uid)
          : const DummyCareRepository();

      return AppBootstrap(
        repository: repository,
        notificationService: notificationService,
        repositoryFactory: factory,
      );
    } catch (error, stackTrace) {
      debugPrint('AppBootstrap Firebase fallback to empty: $error');
      debugPrintStack(stackTrace: stackTrace);
      return const AppBootstrap(
        repository: DummyCareRepository(),
        notificationService: notificationService,
      );
    }
  }

  final CareRepository repository;
  final AppNotificationService notificationService;
  final CareRepository Function(String uid)? repositoryFactory;
}
