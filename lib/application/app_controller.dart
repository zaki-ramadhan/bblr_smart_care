import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'app_action_result.dart';
import '../data/models/alert_item.dart';
import '../data/models/baby_profile.dart';
import '../data/models/care_notification.dart';
import '../data/models/reminder_setting.dart';
import '../data/models/user_profile.dart';
import '../data/models/weight_entry.dart';
import '../data/repositories/care_repository.dart';
import '../services/notification/app_notification_service.dart';
import '../core/navigation/app_tab.dart';
import '../bootstrap/app_seeder.dart';

enum AuthStatus { initial, authenticated, unauthenticated }

class AppController extends ChangeNotifier {
  AppController({
    required CareRepository repository,
    required AppNotificationService notificationService,
    CareRepository Function(String uid)? repositoryFactory,
  }) : _repository = repository,
       _notificationService = notificationService,
       _repositoryFactory = repositoryFactory;

  final CareRepository _repository;
  final AppNotificationService _notificationService;
  final CareRepository Function(String uid)? _repositoryFactory;
  late CareRepository _activeRepository = _repository;

  AuthStatus _authStatus = AuthStatus.initial;
  AuthStatus get authStatus => _authStatus;

  AppTab _currentTab = AppTab.home;
  AppTab get currentTab => _currentTab;

  void setTab(AppTab tab) {
    if (_currentTab == tab) return;
    _currentTab = tab;
    notifyListeners();
  }

  bool _isLoading = true;
  bool _didLoad = false;
  String? _loadErrorMessage;
  BabyProfile? _baby;
  List<WeightEntry> _entries = const [];
  ReminderSetting? _reminder;
  List<AlertItem> _alerts = const [];
  List<CareNotification> _notifications = const [];
  UserProfile _userProfile = const UserProfile.empty();
  bool _needsBabySetup = false;

  bool get isLoading => _isLoading;
  bool get hasLoaded => _didLoad;
  bool get hasLoadError => _loadErrorMessage != null;
  String? get loadErrorMessage => _loadErrorMessage;
  BabyProfile? get baby => _baby;
  List<WeightEntry> get entries => _entries;
  ReminderSetting? get reminder => _reminder;
  List<AlertItem> get alerts => _alerts;
  List<CareNotification> get notifications => _notifications;
  UserProfile get userProfile => _userProfile;
  bool get needsBabySetup => _needsBabySetup;

  WeightEntry? get latestEntry => _entries.isEmpty ? null : _entries.last;
  WeightEntry? get previousEntry =>
      _entries.length < 2 ? null : _entries[_entries.length - 2];

  int get latestGainGram {
    if (latestEntry == null || previousEntry == null) return 0;
    return latestEntry!.weightGram - previousEntry!.weightGram;
  }

  double get averageWeeklyGainGram {
    if (_entries.length < 2) return 0;
    final totalGain = _entries.last.weightGram - _entries.first.weightGram;
    return totalGain / (_entries.length - 1);
  }

  int get unreadNotificationCount =>
      _notifications.where((n) => n.unread).length;

  void clearNeedsBabySetup() => _needsBabySetup = false;

  Future<void> load({bool force = false}) async {
    if (_didLoad && !force) return;

    _isLoading = true;
    _loadErrorMessage = null;
    notifyListeners();

    try {
      _initializeNotifications().ignore();

      if (_repositoryFactory == null) {
        _authStatus = AuthStatus.authenticated;
        await _reloadAllState();
        await _syncReminderSchedule();
        _didLoad = true;
        return;
      }

      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        _authStatus = AuthStatus.authenticated;
        final repositoryFactory = _repositoryFactory;
        _activeRepository = repositoryFactory(user.uid);
        await AppSeeder.runIfNeeded(FirebaseFirestore.instance, 'baby-${user.uid}');
        await _loadUserProfile(user);
        await _reloadAllState();
        await _syncReminderSchedule();
        await _notificationService.bindCurrentUser(
          userId: user.uid,
          babyId: _baby?.id,
        );
      } else {
        _authStatus = AuthStatus.unauthenticated;
        await _notificationService.unbindCurrentUser();
        await _notificationService.cancelDailyReminder();
      }
      _didLoad = true;
    } catch (error, stackTrace) {
      debugPrint('AppController.load failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      _loadErrorMessage = 'Data aplikasi gagal dimuat.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> retryLoad() => load(force: true);

  Future<AppActionResult> login(String username, String password) async {
    try {
      final input = username.trim().toLowerCase();
      String loginEmail;
      
      if (input == 'admin') {
        loginEmail = 'admin@bblr.test';
      } else if (input == 'user') {
        loginEmail = 'user@bblr.test';
      } else if (input.contains('@')) {
        loginEmail = input;
      } else {
        try {
          final snap = await FirebaseFirestore.instance
              .collection('users')
              .where('username', isEqualTo: input)
              .limit(1)
              .get();
          if (snap.docs.isNotEmpty) {
            final data = snap.docs.first.data();
            loginEmail = data['authEmail'] as String? ??
                data['email'] as String? ??
                '$input@bblrsmartcare.local';
          } else {
            loginEmail = '$input@bblrsmartcare.local';
          }
        } catch (_) {
          loginEmail = '$input@bblrsmartcare.local';
        }
      }

      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: loginEmail,
        password: password,
      );
      final user = credential.user!;
      await _loadUserProfile(user);
      _authStatus = AuthStatus.authenticated;
      _currentTab = AppTab.home;
      _loadErrorMessage = null;
      final repositoryFactory = _repositoryFactory;
      if (repositoryFactory != null) {
        _activeRepository = repositoryFactory(user.uid);
      }
      await _reloadAllState();
      await _syncReminderSchedule();
      await _notificationService.bindCurrentUser(
        userId: user.uid,
        babyId: _baby?.id,
      );
      _didLoad = true;
      notifyListeners();
      return const AppActionResult.success('Berhasil masuk.');
    } on FirebaseAuthException catch (e) {
      debugPrint(
        'FirebaseAuthException login: code=${e.code} msg=${e.message}',
      );
      final message = switch (e.code) {
        'invalid-credential' =>
          'Username atau password salah. Silakan periksa kembali.',
        'user-not-found' =>
          'Akun tidak ditemukan. Periksa kembali username Anda.',
        'wrong-password' => 'Password salah. Silakan coba lagi.',
        'invalid-email' => 'Format username/email tidak valid.',
        'user-disabled' => 'Akun ini telah dinonaktifkan.',
        'too-many-requests' => 'Terlalu banyak percobaan. Coba lagi nanti.',
        _ => 'Gagal masuk (${e.code}): ${e.message ?? '-'}',
      };
      return AppActionResult.failure(message);
    } catch (_) {
      return const AppActionResult.failure(
        'Gagal masuk. Periksa koneksi internet Anda.',
      );
    }
  }

  Future<AppActionResult> register({
    required String name,
    required String username,
    required String password,
    required int ageYears,
    String? email,
    String parity = 'Belum diisi',
    String pregnancyInterval = 'Belum diisi',
    String prematureHistory = 'Belum diisi',
    String multiplePregnancyHistory = 'Belum diisi',
  }) async {
    try {
      final generatedEmail = '${username.trim().toLowerCase()}@bblrsmartcare.local';
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: generatedEmail,
            password: password,
          );
      final user = credential.user!;
      await user.updateDisplayName(name.trim());
      final realEmail = email?.trim() ?? '';
      
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'name': name.trim(),
        'email': realEmail,
        'username': username.trim().toLowerCase(),
        'authEmail': generatedEmail,
        'phone': '',
        'role': 'Orang Tua',
        'ageYears': ageYears,
        'ageRecordedAt': Timestamp.now(),
        'parity': parity,
        'pregnancyInterval': pregnancyInterval,
        'prematureHistory': prematureHistory,
        'multiplePregnancyHistory': multiplePregnancyHistory,
        'createdAt': FieldValue.serverTimestamp(),
      });
      _userProfile = UserProfile(
        name: name.trim(),
        email: realEmail,
        username: username.trim().toLowerCase(),
        phone: '',
        ageYears: ageYears,
        ageRecordedAt: DateTime.now(),
        parity: parity,
        pregnancyInterval: pregnancyInterval,
        prematureHistory: prematureHistory,
        multiplePregnancyHistory: multiplePregnancyHistory,
      );
      _authStatus = AuthStatus.authenticated;
      _currentTab = AppTab.home;
      _loadErrorMessage = null;
      _needsBabySetup = true;
      final repositoryFactory = _repositoryFactory;
      if (repositoryFactory != null) {
        _activeRepository = repositoryFactory(user.uid);
      }
      await _reloadAllState();
      await _syncReminderSchedule();
      await _notificationService.bindCurrentUser(
        userId: user.uid,
        babyId: _baby?.id,
      );
      _didLoad = true;
      notifyListeners();
      return const AppActionResult.success('Akun berhasil dibuat.');
    } on FirebaseAuthException catch (e) {
      final message = switch (e.code) {
        'email-already-in-use' => 'Username ini sudah terdaftar. Silakan pilih username lain.',
        'invalid-email' => 'Format username tidak valid.',
        'weak-password' =>
          'Password terlalu lemah. Gunakan minimal 6 karakter.',
        _ => 'Gagal membuat akun: ${e.message ?? e.code}',
      };
      return AppActionResult.failure(message);
    } catch (_) {
      return const AppActionResult.failure(
        'Gagal membuat akun. Periksa koneksi internet Anda.',
      );
    }
  }

  Future<AppActionResult> logout() async {
    return _guardAction(
      successMessage: 'Berhasil keluar.',
      failureMessage: 'Gagal keluar.',
      action: () async {
        await _notificationService.unbindCurrentUser();
        await _notificationService.cancelDailyReminder();
        await FirebaseAuth.instance.signOut();
        _authStatus = AuthStatus.unauthenticated;
        _userProfile = const UserProfile.empty();
        _baby = null;
        _entries = const [];
        _reminder = null;
        _alerts = const [];
        _notifications = const [];
        _didLoad = false;
      },
    );
  }

  Future<AppActionResult> seedTestUsers() async {
    try {
      const testUsers = [
        (
          'user@bblr.test',
          'User1234!',
          'Ibu Aini',
          '081234567890',
          'Orang Tua',
        ),
        (
          'admin@bblr.test',
          'Admin1234!',
          'Admin BBLR',
          '089876543210',
          'Admin',
        ),
      ];
      final firestore = FirebaseFirestore.instance;
      final results = <String>[];
      for (final (email, password, name, phone, role) in testUsers) {
        try {
          final cred = await FirebaseAuth.instance
              .createUserWithEmailAndPassword(email: email, password: password);
          await cred.user!.updateDisplayName(name);
          await firestore.collection('users').doc(cred.user!.uid).set({
            'name': name,
            'email': email,
            'phone': phone,
            'role': role,
            'createdAt': FieldValue.serverTimestamp(),
          });
          await FirebaseAuth.instance.signOut();
          results.add('✓ $email');
        } on FirebaseAuthException catch (e) {
          results.add(
            e.code == 'email-already-in-use'
                ? '~ $email (sudah ada)'
                : '✗ $email (${e.code})',
          );
        }
      }
      notifyListeners();
      return AppActionResult.success('Selesai:\n${results.join('\n')}');
    } catch (e) {
      return AppActionResult.failure('Gagal seed: $e');
    }
  }

  Future<AppActionResult> initializeReminder() async {
    return _guardAction(
      successMessage: 'Pengingat berhasil diaktifkan.',
      failureMessage: 'Pengingat gagal diinisialisasi.',
      action: () async {
        const defaultReminder = ReminderSetting(
          hour: 8,
          minute: 0,
          timezone: 'Asia/Jakarta',
          enabled: true,
        );

        final now = DateTime.now();
        final chosen = DateTime(now.year, now.month, now.day, defaultReminder.hour, defaultReminder.minute);
        
        // Pengecekan standar untuk inisialisasi default (08:00)
        if (chosen.isAfter(now) && chosen.difference(now).inSeconds < 120) {
          throw 'Waktu pendaftaran terlalu dekat dengan jam 08:00. Mohon tunggu 2 menit atau coba lagi sesaat lagi agar pengingat dapat terjadwal.';
        }

        await _activeRepository.saveReminderSetting(defaultReminder);
        await _notificationService.scheduleDailyReminder(defaultReminder);
        await _reloadAllState();
      },
    );
  }

  Future<AppActionResult> setupBaby({
    required BabyProfile profile,
    required int initialWeightGram,
  }) async {
    return _guardAction(
      successMessage: 'Data bayi berhasil disimpan.',
      failureMessage: 'Data bayi gagal disimpan.',
      action: () async {
        await _activeRepository.saveBabyProfile(profile);
        await _activeRepository.saveWeightEntry(
          WeightEntry(
            id: 'weight-${DateTime.now().microsecondsSinceEpoch}',
            measuredAt: DateTime.now(),
            weightGram: initialWeightGram,
            note: 'Berat awal',
          ),
        );
        await _reloadAllState();
        await _bindNotificationUserIfNeeded();
      },
    );
  }

  Future<AppActionResult> saveBabyProfile(BabyProfile profile) async {
    return _guardAction(
      successMessage: 'Data bayi berhasil disimpan.',
      failureMessage: 'Data bayi gagal disimpan.',
      action: () async {
        await _activeRepository.saveBabyProfile(profile);
        await _reloadAllState();
        await _bindNotificationUserIfNeeded();
      },
    );
  }

  Future<AppActionResult> updateUserProfile(UserProfile profile) async {
    return _guardAction(
      successMessage: 'Profil berhasil diperbarui.',
      failureMessage: 'Profil gagal diperbarui.',
      action: () async {
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          await user.updateDisplayName(profile.name);
          await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .set({
                'name': profile.name,
                'email': profile.email,
                'phone': profile.phone,
                'ageYears': profile.ageYears,
                'ageRecordedAt': profile.ageRecordedAt != null
                    ? Timestamp.fromDate(profile.ageRecordedAt!)
                    : null,
                'parity': profile.parity,
                'pregnancyInterval': profile.pregnancyInterval,
                'prematureHistory': profile.prematureHistory,
                'multiplePregnancyHistory': profile.multiplePregnancyHistory,
                'birthDate': profile.birthDate != null
                    ? Timestamp.fromDate(profile.birthDate!)
                    : null,
              }, SetOptions(merge: true));
        }
        _userProfile = profile;
      },
    );
  }

  Future<AppActionResult> updatePassword({required String newPassword}) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        return const AppActionResult.failure(
          'Sesi tidak valid. Silakan masuk ulang.',
        );
      }
      await user.updatePassword(newPassword);
      return const AppActionResult.success('Password berhasil diperbarui.');
    } on FirebaseAuthException catch (e) {
      final message = switch (e.code) {
        'weak-password' =>
          'Password terlalu lemah. Gunakan minimal 6 karakter.',
        'requires-recent-login' => 'Sesi kadaluarsa. Silakan masuk ulang.',
        _ => 'Gagal memperbarui password: ${e.message ?? e.code}',
      };
      return AppActionResult.failure(message);
    } catch (_) {
      return const AppActionResult.failure('Gagal memperbarui password.');
    }
  }

  Future<AppActionResult> addWeightEntry({
    required int weightGram,
    required DateTime measuredAt,
    String note = '',
  }) async {
    return _guardAction(
      successMessage: 'Data timbang berhasil disimpan.',
      failureMessage: 'Data timbang gagal disimpan.',
      action: () async {
        await _activeRepository.saveWeightEntry(
          WeightEntry(
            id: 'weight-${DateTime.now().microsecondsSinceEpoch}',
            measuredAt: measuredAt,
            weightGram: weightGram,
            note: note.trim(),
          ),
        );
        await _pushInfoNotification(
          title: 'Data berat disimpan',
          message: 'Catatan timbang terbaru sudah masuk ke riwayat.',
          channel: NotificationChannel.inApp,
        );
        await _reloadAllState();
      },
    );
  }

  Future<AppActionResult> updateWeightEntry({
    required String id,
    required int weightGram,
    required DateTime measuredAt,
    String note = '',
  }) async {
    return _guardAction(
      successMessage: 'Data timbang berhasil diperbarui.',
      failureMessage: 'Data timbang gagal diperbarui.',
      action: () async {
        await _activeRepository.updateWeightEntry(
          WeightEntry(
            id: id,
            measuredAt: measuredAt,
            weightGram: weightGram,
            note: note.trim(),
          ),
        );
        await _reloadAllState();
      },
    );
  }

  Future<AppActionResult> deleteWeightEntry(String entryId) async {
    final sorted = [..._entries]
      ..sort((a, b) => a.measuredAt.compareTo(b.measuredAt));
    if (sorted.isNotEmpty && sorted.first.id == entryId) {
      return const AppActionResult.failure(
        'Data berat badan awal tidak dapat dihapus, hanya bisa diedit.',
      );
    }
    return _guardAction(
      successMessage: 'Data timbang berhasil dihapus.',
      failureMessage: 'Data timbang gagal dihapus.',
      action: () async {
        await _activeRepository.deleteWeightEntry(entryId);
        await _reloadAllState();
      },
    );
  }

  Future<AppActionResult> toggleReminder(bool enabled) async {
    final reminder = _reminder;
    if (reminder == null) {
      return const AppActionResult.failure(
        'Pengaturan pengingat belum tersedia.',
      );
    }
    return _guardAction(
      successMessage: enabled
          ? 'Pengingat mingguan berhasil diaktifkan.'
          : 'Pengingat mingguan berhasil dimatikan.',
      failureMessage: enabled
          ? 'Pengingat mingguan gagal diaktifkan.'
          : 'Pengingat mingguan gagal dimatikan.',
      action: () async {
        final next = reminder.copyWith(enabled: enabled);
        await _activeRepository.saveReminderSetting(next);
        if (enabled) {
          await _notificationService.scheduleDailyReminder(next);
        } else {
          await _notificationService.cancelDailyReminder();
        }
        await _pushInfoNotification(
          title: enabled ? 'Pengingat diaktifkan' : 'Pengingat dimatikan',
          message: enabled
              ? 'Pengingat timbang mingguan akan dikirim sesuai jadwal.'
              : 'Pengingat mingguan tidak akan dikirim sampai diaktifkan lagi.',
          channel: NotificationChannel.localReminder,
        );
        await _reloadAllState();
      },
    );
  }

  Future<AppActionResult> updateReminderTime(TimeOfDay time) async {
    final reminder = _reminder;
    if (reminder == null) {
      return const AppActionResult.failure(
        'Pengaturan pengingat belum tersedia.',
      );
    }
    return _guardAction(
      successMessage: 'Jadwal pengingat berhasil diperbarui.',
      failureMessage: 'Jadwal pengingat gagal diperbarui.',
      action: () async {
        final now = DateTime.now();
        final chosen = DateTime(now.year, now.month, now.day, time.hour, time.minute);
        
        // 1. Cek jika menit yang dipilih sama persis dengan menit sekarang
        if (now.hour == time.hour && now.minute == time.minute) {
          throw 'Peringatan: Tidak bisa mengatur pengingat di menit yang sama dengan waktu sekarang. Silakan pilih minimal 2 menit ke depan.';
        }

        // 2. Cegah penjadwalan jika terlalu dekat (kurang dari 2 menit ke depan)
        // Hal ini untuk menghindari error "Exact Alarm" pada sistem Android atau notifikasi tidak muncul.
        if (chosen.isAfter(now) && chosen.difference(now).inSeconds < 120) {
          throw 'Waktu terlalu dekat. Harap beri jarak minimal 2 menit dari waktu sekarang agar pengingat dapat didaftarkan oleh sistem.';
        }

        final next = reminder.copyWith(hour: time.hour, minute: time.minute);
        await _activeRepository.saveReminderSetting(next);
        if (next.enabled) {
          await _notificationService.scheduleDailyReminder(next);
        }
        await _pushInfoNotification(
          title: 'Jadwal pengingat diperbarui',
          message: 'Jadwal timbang mingguan sudah diubah.',
          channel: NotificationChannel.localReminder,
        );
        await _reloadAllState();
      },
    );
  }

  Future<AppActionResult> resolveAlert(String alertId) async {
    return _guardAction(
      successMessage: 'Alert berhasil ditandai selesai.',
      failureMessage: 'Alert gagal diperbarui.',
      action: () async {
        await _activeRepository.markAlertResolved(alertId);
        await _pushInfoNotification(
          title: 'Alert diperbarui',
          message: 'Status alert sudah ditandai selesai.',
          channel: NotificationChannel.inApp,
        );
        await _reloadAllState();
      },
    );
  }

  Future<AppActionResult> markAllNotificationsRead() async {
    return _guardAction(
      successMessage: 'Semua notifikasi berhasil ditandai dibaca.',
      failureMessage: 'Notifikasi gagal diperbarui.',
      action: () async {
        await _activeRepository.markAllNotificationsRead();
        await _reloadAllState();
      },
    );
  }

  Future<void> _initializeNotifications() async {
    await _notificationService.initialize();
    await _notificationService.initializeRemoteMessaging();
    await _notificationService.requestPermissions();
  }

  Future<void> _syncReminderSchedule() async {
    final setting = _reminder;
    if (setting == null) {
      return;
    }

    await _initializeNotifications();
    if (setting.enabled) {
      await _notificationService.scheduleDailyReminder(setting);
    } else {
      await _notificationService.cancelDailyReminder();
    }
  }

  Future<void> _bindNotificationUserIfNeeded() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _repositoryFactory == null) {
      return;
    }
    await _notificationService.bindCurrentUser(
      userId: user.uid,
      babyId: _baby?.id,
    );
  }

  Future<void> _loadUserProfile(User user) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (doc.exists) {
        final data = doc.data()!;
        final birthTs = data['birthDate'];
        final ageRecordedTs = data['ageRecordedAt'];
        final emailVal = data['email'] as String? ?? '';
        final usernameVal = data['username'] as String? ?? '';
        final authEmailVal = data['authEmail'] as String? ?? '';

        String finalUsername = usernameVal;
        if (finalUsername.isEmpty) {
          finalUsername = user.email!.split('@').first.replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '');
          if (finalUsername.length < 3) finalUsername = '${finalUsername}123';
        }

        if (usernameVal.isEmpty || authEmailVal.isEmpty) {
          FirebaseFirestore.instance.collection('users').doc(user.uid).update({
            'username': finalUsername,
            'authEmail': user.email,
          }).ignore();
        }

        _userProfile = UserProfile(
          name: data['name'] as String? ?? user.displayName ?? '',
          email: emailVal.isNotEmpty ? emailVal : (user.email != null && !user.email!.endsWith('@bblrsmartcare.local') ? user.email! : ''),
          username: finalUsername,
          phone: data['phone'] as String? ?? '',
          role: data['role'] as String? ?? 'Orang Tua',
          ageYears: (data['ageYears'] as num?)?.toInt(),
          ageRecordedAt: ageRecordedTs is Timestamp
              ? ageRecordedTs.toDate()
              : null,
          parity: data['parity'] as String? ?? 'Belum diisi',
          pregnancyInterval:
              data['pregnancyInterval'] as String? ?? 'Belum diisi',
          prematureHistory:
              data['prematureHistory'] as String? ?? 'Belum diisi',
          multiplePregnancyHistory:
              data['multiplePregnancyHistory'] as String? ?? 'Belum diisi',
          birthDate: birthTs is Timestamp ? birthTs.toDate() : null,
        );
      } else {
        _userProfile = UserProfile(
          name: user.displayName ?? '',
          email: user.email != null && !user.email!.endsWith('@bblrsmartcare.local') ? user.email! : '',
          username: user.email != null && user.email!.endsWith('@bblrsmartcare.local') ? user.email!.split('@').first : '',
          phone: '',
        );
      }
    } catch (_) {
      _userProfile = UserProfile(
        name: user.displayName ?? '',
        email: user.email != null && !user.email!.endsWith('@bblrsmartcare.local') ? user.email! : '',
        username: user.email != null && user.email!.endsWith('@bblrsmartcare.local') ? user.email!.split('@').first : '',
        phone: '',
      );
    }
  }

  Future<void> _reloadAllState() async {
    _baby = await _activeRepository.getBabyProfile();
    _entries = await _activeRepository.getWeightEntries();
    _reminder = await _activeRepository.getReminderSetting();
    _alerts = await _activeRepository.getAlerts();
    _notifications = await _activeRepository.getNotifications();
  }

  Future<void> _pushInfoNotification({
    required String title,
    required String message,
    required NotificationChannel channel,
  }) async {
    await _activeRepository.addNotification(
      CareNotification(
        id: 'notification-${DateTime.now().microsecondsSinceEpoch}',
        title: title,
        message: message,
        createdAt: DateTime.now(),
        channel: channel,
      ),
    );
  }

  Future<AppActionResult> _guardAction({
    required String successMessage,
    required String failureMessage,
    required Future<void> Function() action,
  }) async {
    try {
      await action();
      notifyListeners();
      return AppActionResult.success(successMessage);
    } catch (error, stackTrace) {
      debugPrint('AppController action failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      
      if (error is String) {
        return AppActionResult.failure(error);
      }
      
      // Menerjemahkan error teknis ke bahasa awam yang memandu
      String friendlyError = failureMessage;
      if (error is FirebaseException) {
        friendlyError = switch (error.code) {
          'permission-denied' => 'Akses ditolak. Silakan coba masuk ulang ke akun Anda.',
          'unavailable' => 'Koneksi internet terputus. Silakan periksa jaringan Anda.',
          'deadline-exceeded' => 'Waktu koneksi habis. Silakan coba beberapa saat lagi.',
          _ => failureMessage,
        };
      } else {
        final errStr = error.toString().toLowerCase();
        if (errStr.contains('network') || errStr.contains('connection') || errStr.contains('offline')) {
          friendlyError = 'Koneksi internet terganggu. Silakan periksa jaringan Anda.';
        }
      }
      
      return AppActionResult.failure(friendlyError);
    }
  }
}
