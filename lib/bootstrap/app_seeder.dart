import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../data/dummy/dummy_data.dart';
import '../data/repositories/firebase_care_repository.dart';
import '../data/models/baby_profile.dart';

abstract final class AppSeeder {
  static Future<void> runIfNeeded(FirebaseFirestore firestore, String babyId) async {
    final babyRef = firestore.collection('babies').doc(babyId);
    final repo = FirebaseCareRepository(firestore: firestore, babyId: babyId);
    
    final babyDoc = await babyRef.get();
    if (!babyDoc.exists) {
      debugPrint('AppSeeder: seeding Firestore for $babyId...');
      await repo.saveBabyProfile(BabyProfile(
        id: babyId,
        name: DummyData.baby.name,
        ageDays: DummyData.baby.ageDays,
        categoryLabel: DummyData.baby.categoryLabel,
        targetMinGainGram: DummyData.baby.targetMinGainGram,
        targetMaxGainGram: DummyData.baby.targetMaxGainGram,
      ));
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
      debugPrint('AppSeeder: data done for $babyId.');
    } else {
      final entries = await repo.getWeightEntries();
      if (entries.length < 15) {
        debugPrint('AppSeeder: updating weight entries to daily data for $babyId...');
        final entriesSnapshot = await babyRef.collection('weight_entries').get();
        final batch = firestore.batch();
        for (final doc in entriesSnapshot.docs) {
          batch.delete(doc.reference);
        }
        await batch.commit();

        for (final entry in DummyData.weightEntries) {
          await repo.saveWeightEntry(entry);
        }
        debugPrint('AppSeeder: daily weight entries update done.');
      }
    }
  }
}
