import 'package:flutter/material.dart';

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

enum AuthStatus { initial, authenticated, unauthenticated }

class AppController extends ChangeNotifier {
  AppController({
    required CareRepository repository,
    required AppNotificationService notificationService,
  }) : _repository = repository,
       _notificationService = notificationService;

  final CareRepository _repository;
  final AppNotificationService _notificationService;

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
  UserProfile _userProfile = const UserProfile(
    name: 'Ibu Aini',
    email: 'ibu.aini@example.com',
    phone: '081234567890',
  );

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

  WeightEntry? get latestEntry => _entries.isEmpty ? null : _entries.last;

  WeightEntry? get previousEntry =>
      _entries.length < 2 ? null : _entries[_entries.length - 2];

  int get latestGainGram {
    if (latestEntry == null || previousEntry == null) {
      return 0;
    }
    return latestEntry!.weightGram - previousEntry!.weightGram;
  }

  int get unreadNotificationCount =>
      _notifications.where((item) => item.unread).length;

  Future<void> load({bool force = false}) async {
    if (_didLoad && !force) {
      return;
    }

    _isLoading = true;
    _loadErrorMessage = null;
    notifyListeners();

    try {
      await _initializeNotifications();
      
      // Simulating splash and auth check
      await Future.delayed(const Duration(seconds: 2));
      _authStatus = AuthStatus.unauthenticated;
      
      await _reloadAllState();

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

  Future<AppActionResult> login(String email, String password) async {
    return _guardAction(
      successMessage: 'Berhasil masuk.',
      failureMessage: 'Gagal masuk. Periksa kembali email dan password.',
      action: () async {
        await Future.delayed(const Duration(seconds: 1));
        _authStatus = AuthStatus.authenticated;
        _currentTab = AppTab.home;
      },
    );
  }

  Future<AppActionResult> logout() async {
    return _guardAction(
      successMessage: 'Berhasil keluar.',
      failureMessage: 'Gagal keluar.',
      action: () async {
        await Future.delayed(const Duration(milliseconds: 500));
        _authStatus = AuthStatus.unauthenticated;
      },
    );
  }

  Future<void> retryLoad() => load(force: true);

  Future<AppActionResult> updateUserProfile(UserProfile profile) async {
    return _guardAction(
      successMessage: 'Profil berhasil diperbarui.',
      failureMessage: 'Profil gagal diperbarui.',
      action: () async {
        _userProfile = profile;
      },
    );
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
        final entry = WeightEntry(
          id: 'weight-${DateTime.now().microsecondsSinceEpoch}',
          measuredAt: measuredAt,
          weightGram: weightGram,
          note: note.trim(),
        );

        await _repository.saveWeightEntry(entry);
        await _pushInfoNotification(
          title: 'Data berat disimpan',
          message: 'Catatan timbang terbaru sudah masuk ke riwayat.',
          channel: NotificationChannel.inApp,
        );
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
          ? 'Pengingat harian berhasil diaktifkan.'
          : 'Pengingat harian berhasil dimatikan.',
      failureMessage: enabled
          ? 'Pengingat harian gagal diaktifkan.'
          : 'Pengingat harian gagal dimatikan.',
      action: () async {
        final next = reminder.copyWith(enabled: enabled);
        await _repository.saveReminderSetting(next);

        if (enabled) {
          await _notificationService.scheduleDailyReminder(next);
        } else {
          await _notificationService.cancelDailyReminder();
        }

        await _pushInfoNotification(
          title: enabled ? 'Pengingat diaktifkan' : 'Pengingat dimatikan',
          message: enabled
              ? 'Pengingat timbang harian akan dikirim sesuai jadwal.'
              : 'Pengingat harian tidak akan dikirim sampai diaktifkan lagi.',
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
        final next = reminder.copyWith(hour: time.hour, minute: time.minute);
        await _repository.saveReminderSetting(next);

        if (next.enabled) {
          await _notificationService.scheduleDailyReminder(next);
        }

        await _pushInfoNotification(
          title: 'Jadwal pengingat diperbarui',
          message: 'Jadwal timbang harian sudah diubah.',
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
        await _repository.markAlertResolved(alertId);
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
        await _repository.markAllNotificationsRead();
        await _reloadAllState();
      },
    );
  }

  Future<void> _pushInfoNotification({
    required String title,
    required String message,
    required NotificationChannel channel,
  }) async {
    await _repository.addNotification(
      CareNotification(
        id: 'notification-${DateTime.now().microsecondsSinceEpoch}',
        title: title,
        message: message,
        createdAt: DateTime.now(),
        channel: channel,
      ),
    );
  }

  Future<void> _initializeNotifications() async {
    await _notificationService.initialize();
    await _notificationService.requestPermissions();
  }

  Future<void> _reloadAllState() async {
    _baby = await _repository.getBabyProfile();
    _entries = await _repository.getWeightEntries();
    _reminder = await _repository.getReminderSetting();
    _alerts = await _repository.getAlerts();
    _notifications = await _repository.getNotifications();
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
      return AppActionResult.failure(failureMessage);
    }
  }
}
