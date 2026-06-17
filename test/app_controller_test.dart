import 'package:bblr_smart_care/application/app_controller.dart';
import 'package:bblr_smart_care/data/dummy/dummy_data.dart';
import 'package:bblr_smart_care/data/models/alert_item.dart';
import 'package:bblr_smart_care/data/models/baby_profile.dart';
import 'package:bblr_smart_care/data/models/care_notification.dart';
import 'package:bblr_smart_care/data/models/reminder_setting.dart';
import 'package:bblr_smart_care/data/models/weight_entry.dart';
import 'package:bblr_smart_care/data/repositories/care_repository.dart';
import 'package:bblr_smart_care/services/notification/app_notification_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('load populates initial state', () async {
    final controller = AppController(
      repository: _MemoryRepository(),
      notificationService: const _FakeNotificationService(),
    );

    await controller.load();

    expect(controller.hasLoaded, true);
    expect(controller.baby?.name, DummyData.baby.name);
    expect(controller.entries, isNotEmpty);
    expect(controller.reminder?.enabled, true);
  });

  test('addWeightEntry appends entry and notification', () async {
    final repository = _MemoryRepository();
    final controller = AppController(
      repository: repository,
      notificationService: const _FakeNotificationService(),
    );

    await controller.load();
    final beforeEntries = controller.entries.length;
    final beforeNotifications = controller.notifications.length;

    final result = await controller.addWeightEntry(
      weightGram: 2250,
      measuredAt: DateTime(2026, 5, 22, 8),
      note: 'Uji simpan',
    );

    expect(result.isSuccess, true);
    expect(controller.entries.length, beforeEntries + 1);
    expect(controller.notifications.length, beforeNotifications + 1);
    expect(controller.latestEntry?.weightGram, 2250);
  });

  test('retryLoad recovers from first failure', () async {
    final repository = _FailOnceRepository();
    final controller = AppController(
      repository: repository,
      notificationService: const _FakeNotificationService(),
    );

    await controller.load();
    expect(controller.hasLoadError, true);
    expect(controller.baby, isNull);

    await controller.retryLoad();
    expect(controller.hasLoadError, false);
    expect(controller.baby?.id, DummyData.baby.id);
  });
}

class _MemoryRepository implements CareRepository {
  _MemoryRepository()
    : _baby = DummyData.baby,
      _entries = [...DummyData.weightEntries],
      _reminder = DummyData.reminder,
      _alerts = [...DummyData.alerts],
      _notifications = [...DummyData.notifications];

  final BabyProfile _baby;
  final List<WeightEntry> _entries;
  ReminderSetting _reminder;
  final List<AlertItem> _alerts;
  final List<CareNotification> _notifications;

  @override
  Future<void> addNotification(CareNotification notification) async {
    _notifications.insert(0, notification);
  }

  @override
  Future<List<AlertItem>> getAlerts() async => [..._alerts];

  @override
  Future<BabyProfile> getBabyProfile() async => _baby;

  @override
  Future<List<CareNotification>> getNotifications() async => [
    ..._notifications,
  ];

  @override
  Future<ReminderSetting> getReminderSetting() async => _reminder;

  @override
  Future<List<WeightEntry>> getWeightEntries() async =>
      [..._entries]..sort((a, b) => a.measuredAt.compareTo(b.measuredAt));

  @override
  Future<void> markAlertResolved(String alertId) async {
    final index = _alerts.indexWhere((item) => item.id == alertId);
    if (index == -1) {
      return;
    }
    _alerts[index] = _alerts[index].copyWith(resolved: true);
  }

  @override
  Future<void> markAllNotificationsRead() async {
    for (var index = 0; index < _notifications.length; index++) {
      _notifications[index] = _notifications[index].copyWith(unread: false);
    }
  }

  @override
  Future<void> saveReminderSetting(ReminderSetting setting) async {
    _reminder = setting;
  }

  @override
  Future<void> saveBabyProfile(BabyProfile profile) async {}

  @override
  Future<void> saveAlert(AlertItem alert) async {
    _alerts.add(alert);
  }

  @override
  Future<void> saveWeightEntry(WeightEntry entry) async {
    _entries.add(entry);
  }
}

class _FailOnceRepository extends _MemoryRepository {
  bool _shouldFail = true;

  @override
  Future<BabyProfile> getBabyProfile() async {
    if (_shouldFail) {
      _shouldFail = false;
      throw StateError('Temporary error');
    }
    return super.getBabyProfile();
  }
}

class _FakeNotificationService implements AppNotificationService {
  const _FakeNotificationService();

  @override
  Future<void> bindCurrentUser({
    required String userId,
    String? babyId,
  }) async {}

  @override
  Future<void> cancelDailyReminder() async {}

  @override
  Future<void> initialize() async {}

  @override
  Future<void> requestPermissions() async {}

  @override
  Future<void> scheduleDailyReminder(ReminderSetting setting) async {}

  @override
  Future<void> showInstantNotification({
    required String title,
    required String body,
    required NotificationChannel channel,
  }) async {}

  @override
  Future<void> unbindCurrentUser() async {}

  @override
  Future<void> initializeRemoteMessaging() async {}
}
