import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_timezone/flutter_timezone.dart';

class AndroidDeviceTokenService {
  const AndroidDeviceTokenService();

  static const _platform = 'android';

  static StreamSubscription<String>? _tokenRefreshSubscription;
  static String? _currentUserId;
  static String? _currentBabyId;

  Future<void> bindCurrentUser({required String userId, String? babyId}) async {
    if (!_supportsAndroidPushRegistration) {
      return;
    }

    _currentUserId = userId;
    _currentBabyId = babyId;

    final token = await FirebaseMessaging.instance.getToken();
    if (token != null && token.isNotEmpty) {
      await _upsertToken(
        userId: userId,
        babyId: babyId,
        token: token,
        active: true,
      );
    }

    _tokenRefreshSubscription ??= FirebaseMessaging.instance.onTokenRefresh
        .listen((nextToken) async {
          final activeUserId = _currentUserId;
          if (activeUserId == null || nextToken.isEmpty) {
            return;
          }
          await _upsertToken(
            userId: activeUserId,
            babyId: _currentBabyId,
            token: nextToken,
            active: true,
          );
        });
  }

  Future<void> unbindCurrentUser() async {
    if (!_supportsAndroidPushRegistration) {
      return;
    }

    final userId = _currentUserId;
    if (userId != null) {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null && token.isNotEmpty) {
        await _upsertToken(
          userId: userId,
          babyId: _currentBabyId,
          token: token,
          active: false,
        );
      }
    }

    _currentUserId = null;
    _currentBabyId = null;
  }

  Future<void> _upsertToken({
    required String userId,
    required String? babyId,
    required String token,
    required bool active,
  }) async {
    try {
      final firestore = FirebaseFirestore.instance;
      final timezoneInfo = await FlutterTimezone.getLocalTimezone();
      final tokenDocId = base64Url
          .encode(utf8.encode(token))
          .replaceAll('=', '');
      final userRef = firestore.collection('users').doc(userId);

      await userRef.collection('device_tokens').doc(tokenDocId).set({
        'token': token,
        'platform': _platform,
        'active': active,
        'babyId': babyId,
        'timezone': timezoneInfo.identifier,
        'lastSyncedAt': FieldValue.serverTimestamp(),
        if (active) 'signedOutAt': null,
        if (!active) 'signedOutAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      await userRef.set({
        'lastAndroidDeviceToken': token,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (error, stackTrace) {
      debugPrint('AndroidDeviceTokenService._upsertToken failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  bool get _supportsAndroidPushRegistration {
    if (kIsWeb) {
      return false;
    }
    return defaultTargetPlatform == TargetPlatform.android;
  }
}
