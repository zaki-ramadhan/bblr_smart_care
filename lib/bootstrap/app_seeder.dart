import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../data/dummy/dummy_data.dart';
import '../data/repositories/firebase_care_repository.dart';

abstract final class AppSeeder {
  static const _seededKey = 'seeded_v1';

  /// Runs once per install. Skips if already seeded.
  static Future<void> runIfNeeded(FirebaseFirestore firestore, String babyId) async {
    final metaRef = firestore.collection('_meta').doc(_seededKey);
    final snap = await metaRef.get();
    if (snap.exists) return;

    debugPrint('AppSeeder: seeding Firestore...');
    final repo = FirebaseCareRepository(firestore: firestore, babyId: babyId);

    await repo.saveBabyProfile(DummyData.baby);
    await repo.saveReminderSetting(DummyData.reminder);

    for (final entry in DummyData.weightEntries) {
      await repo.saveWeightEntry(entry);
    }
    for (final alert in DummyData.alerts) {
      await repo.saveAlert(alert);
    }
    for (final notif in DummyData.notifications) {
      await repo.addNotification(notif);
    }

    await metaRef.set({'seededAt': FieldValue.serverTimestamp()});
    debugPrint('AppSeeder: done.');
  }
}
