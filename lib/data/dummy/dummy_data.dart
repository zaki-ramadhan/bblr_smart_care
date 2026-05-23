import '../models/alert_item.dart';
import '../models/baby_profile.dart';
import '../models/care_notification.dart';
import '../models/reminder_setting.dart';
import '../models/weight_entry.dart';

abstract final class DummyData {
  static const baby = BabyProfile(
    id: 'baby-001',
    name: 'Aini Zhafira',
    ageDays: 28,
    categoryLabel: 'BBLR',
    targetMinGainGram: 20,
    targetMaxGainGram: 30,
  );

  static final weightEntries = <WeightEntry>[
    WeightEntry(
      id: 'weight-1',
      measuredAt: DateTime(2026, 5, 15, 8),
      weightGram: 1850,
      note: 'Pagi hari sebelum menyusu.',
    ),
    WeightEntry(
      id: 'weight-2',
      measuredAt: DateTime(2026, 5, 16, 8),
      weightGram: 1910,
    ),
    WeightEntry(
      id: 'weight-3',
      measuredAt: DateTime(2026, 5, 17, 8),
      weightGram: 1990,
    ),
    WeightEntry(
      id: 'weight-4',
      measuredAt: DateTime(2026, 5, 18, 8),
      weightGram: 2050,
    ),
    WeightEntry(
      id: 'weight-5',
      measuredAt: DateTime(2026, 5, 19, 8),
      weightGram: 2110,
    ),
    WeightEntry(
      id: 'weight-6',
      measuredAt: DateTime(2026, 5, 20, 8),
      weightGram: 2150,
    ),
    WeightEntry(
      id: 'weight-7',
      measuredAt: DateTime(2026, 5, 21, 8),
      weightGram: 2190,
      note: 'Bayi tenang, sesi timbang berjalan baik.',
    ),
  ];

  static const reminder = ReminderSetting(
    hour: 8,
    minute: 0,
    timezone: 'Asia/Jakarta',
    enabled: true,
  );

  static final alerts = <AlertItem>[
    AlertItem(
      id: 'alert-1',
      title: 'Kenaikan 2 hari perlu dipantau',
      message:
          'Pastikan sesi timbang dilakukan pada jam yang sama setiap hari.',
      severity: AlertSeverity.medium,
      createdAt: DateTime(2026, 5, 21, 9),
    ),
    AlertItem(
      id: 'alert-2',
      title: 'ASI dan rutinitas timbang',
      message: 'Jaga pola menyusu dan dokumentasikan hasil timbang harian.',
      severity: AlertSeverity.low,
      createdAt: DateTime(2026, 5, 20, 8, 15),
    ),
  ];

  static final notifications = <CareNotification>[
    CareNotification(
      id: 'notif-1',
      title: 'Pengingat aktif',
      message: 'Jadwal timbang harian aktif pukul 08:00.',
      createdAt: DateTime(2026, 5, 21, 7, 30),
      channel: NotificationChannel.localReminder,
    ),
    CareNotification(
      id: 'notif-2',
      title: 'Berat naik sesuai target',
      message: 'Kenaikan harian terakhir berada di atas target minimal.',
      createdAt: DateTime(2026, 5, 20, 8, 30),
      channel: NotificationChannel.inApp,
      unread: false,
    ),
  ];
}
