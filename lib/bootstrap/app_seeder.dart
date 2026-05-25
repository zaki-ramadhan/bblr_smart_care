import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../data/dummy/dummy_data.dart';
import '../data/repositories/firebase_care_repository.dart';

abstract final class AppSeeder {
  static const _seededKey = 'seeded_v1';
  static const _usersSeededKey = 'users_seeded_v1';

  static Future<void> runIfNeeded(FirebaseFirestore firestore, String babyId) async {
    final metaRef = firestore.collection('_meta').doc(_seededKey);
    if (!(await metaRef.get()).exists) {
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
      debugPrint('AppSeeder: data done.');
    }

    final usersRef = firestore.collection('_meta').doc(_usersSeededKey);
    if (!(await usersRef.get()).exists) {
      await _seedTestUsers(firestore);
      await usersRef.set({'seededAt': FieldValue.serverTimestamp()});
    }
  }

  static Future<void> _seedTestUsers(FirebaseFirestore firestore) async {
    const testUsers = [
      _TestUser(
        email: 'user@bblr.test',
        password: 'User1234!',
        name: 'Ibu Aini',
        phone: '081234567890',
        role: 'Orang Tua',
      ),
      _TestUser(
        email: 'admin@bblr.test',
        password: 'Admin1234!',
        name: 'Admin BBLR',
        phone: '089876543210',
        role: 'Admin',
      ),
    ];

    for (final u in testUsers) {
      try {
        final credential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(email: u.email, password: u.password);
        final uid = credential.user!.uid;
        await credential.user!.updateDisplayName(u.name);
        await firestore.collection('users').doc(uid).set({
          'name': u.name,
          'email': u.email,
          'phone': u.phone,
          'role': u.role,
          'createdAt': FieldValue.serverTimestamp(),
        });
        debugPrint('AppSeeder: created user ${u.email}');
        await FirebaseAuth.instance.signOut();
      } on FirebaseAuthException catch (e) {
        if (e.code == 'email-already-in-use') {
          debugPrint('AppSeeder: user ${u.email} already exists, skipping.');
        } else {
          debugPrint('AppSeeder: failed to create ${u.email}: ${e.code}');
        }
      }
    }
  }
}

class _TestUser {
  const _TestUser({
    required this.email,
    required this.password,
    required this.name,
    required this.phone,
    required this.role,
  });
  final String email;
  final String password;
  final String name;
  final String phone;
  final String role;
}
