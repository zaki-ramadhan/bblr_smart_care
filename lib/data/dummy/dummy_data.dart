import '../models/alert_item.dart';
import '../models/baby_profile.dart';
import '../models/care_notification.dart';
import '../models/reminder_setting.dart';
import '../models/weight_entry.dart';

abstract final class DummyData {
  static const baby = BabyProfile(
    id: 'baby-001',
    name: 'Aini Zhafira',
    ageDays: 42,
    categoryLabel: 'BBLR',
    targetMinGainGram: 20,
    targetMaxGainGram: 30,
  );

  static final weightEntries = <WeightEntry>[
    WeightEntry(id: 'w-01', measuredAt: DateTime(2026, 4, 13, 8), weightGram: 1620),
    WeightEntry(id: 'w-02', measuredAt: DateTime(2026, 4, 14, 8), weightGram: 1645),
    WeightEntry(id: 'w-03', measuredAt: DateTime(2026, 4, 15, 8), weightGram: 1670),
    WeightEntry(id: 'w-04', measuredAt: DateTime(2026, 4, 16, 8), weightGram: 1700),
    WeightEntry(id: 'w-05', measuredAt: DateTime(2026, 4, 17, 8), weightGram: 1718),
    WeightEntry(id: 'w-06', measuredAt: DateTime(2026, 4, 18, 8), weightGram: 1740),
    WeightEntry(id: 'w-07', measuredAt: DateTime(2026, 4, 19, 8), weightGram: 1762, note: 'Menyusu lebih aktif.'),
    WeightEntry(id: 'w-08', measuredAt: DateTime(2026, 4, 20, 8), weightGram: 1780),
    WeightEntry(id: 'w-09', measuredAt: DateTime(2026, 4, 21, 8), weightGram: 1800),
    WeightEntry(id: 'w-10', measuredAt: DateTime(2026, 4, 22, 8), weightGram: 1815),
    WeightEntry(id: 'w-11', measuredAt: DateTime(2026, 4, 23, 8), weightGram: 1835),
    WeightEntry(id: 'w-12', measuredAt: DateTime(2026, 4, 24, 8), weightGram: 1850, note: 'Pagi hari sebelum menyusu.'),
    WeightEntry(id: 'w-13', measuredAt: DateTime(2026, 4, 25, 8), weightGram: 1870),
    WeightEntry(id: 'w-14', measuredAt: DateTime(2026, 4, 26, 8), weightGram: 1890),
    WeightEntry(id: 'w-15', measuredAt: DateTime(2026, 4, 27, 8), weightGram: 1912),
    WeightEntry(id: 'w-16', measuredAt: DateTime(2026, 4, 28, 8), weightGram: 1930),
    WeightEntry(id: 'w-17', measuredAt: DateTime(2026, 4, 29, 8), weightGram: 1948),
    WeightEntry(id: 'w-18', measuredAt: DateTime(2026, 4, 30, 8), weightGram: 1960),
    WeightEntry(id: 'w-19', measuredAt: DateTime(2026, 5, 1, 8), weightGram: 1975),
    WeightEntry(id: 'w-20', measuredAt: DateTime(2026, 5, 2, 8), weightGram: 1990),
    WeightEntry(id: 'w-21', measuredAt: DateTime(2026, 5, 3, 8), weightGram: 2010),
    WeightEntry(id: 'w-22', measuredAt: DateTime(2026, 5, 4, 8), weightGram: 2025),
    WeightEntry(id: 'w-23', measuredAt: DateTime(2026, 5, 5, 8), weightGram: 2040),
    WeightEntry(id: 'w-24', measuredAt: DateTime(2026, 5, 6, 8), weightGram: 2055),
    WeightEntry(id: 'w-25', measuredAt: DateTime(2026, 5, 7, 8), weightGram: 2070),
    WeightEntry(id: 'w-26', measuredAt: DateTime(2026, 5, 8, 8), weightGram: 2090),
    WeightEntry(id: 'w-27', measuredAt: DateTime(2026, 5, 9, 8), weightGram: 2105),
    WeightEntry(id: 'w-28', measuredAt: DateTime(2026, 5, 10, 8), weightGram: 2118),
    WeightEntry(id: 'w-29', measuredAt: DateTime(2026, 5, 11, 8), weightGram: 2130),
    WeightEntry(id: 'w-30', measuredAt: DateTime(2026, 5, 12, 8), weightGram: 2145),
    WeightEntry(id: 'w-31', measuredAt: DateTime(2026, 5, 13, 8), weightGram: 2160),
    WeightEntry(id: 'w-32', measuredAt: DateTime(2026, 5, 14, 8), weightGram: 2175),
    WeightEntry(id: 'w-33', measuredAt: DateTime(2026, 5, 15, 8), weightGram: 2190),
    WeightEntry(id: 'w-34', measuredAt: DateTime(2026, 5, 16, 8), weightGram: 2210),
    WeightEntry(id: 'w-35', measuredAt: DateTime(2026, 5, 17, 8), weightGram: 2225),
    WeightEntry(id: 'w-36', measuredAt: DateTime(2026, 5, 18, 8), weightGram: 2240),
    WeightEntry(id: 'w-37', measuredAt: DateTime(2026, 5, 19, 8), weightGram: 2255),
    WeightEntry(id: 'w-38', measuredAt: DateTime(2026, 5, 20, 8), weightGram: 2270),
    WeightEntry(id: 'w-39', measuredAt: DateTime(2026, 5, 21, 8), weightGram: 2285),
    WeightEntry(id: 'w-40', measuredAt: DateTime(2026, 5, 22, 8), weightGram: 2300),
    WeightEntry(id: 'w-41', measuredAt: DateTime(2026, 5, 23, 8), weightGram: 2318),
    WeightEntry(id: 'w-42', measuredAt: DateTime(2026, 5, 24, 8), weightGram: 2335, note: 'Bayi tenang, sesi timbang berjalan baik.'),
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
      title: 'Kenaikan berat sesuai target',
      message: 'Kenaikan 7 hari terakhir rata-rata 22 gram/hari, berada dalam rentang target.',
      severity: AlertSeverity.low,
      createdAt: DateTime(2026, 5, 24, 9),
    ),
    AlertItem(
      id: 'alert-2',
      title: 'Kenaikan 2 hari perlu dipantau',
      message: 'Pastikan sesi timbang dilakukan pada jam yang sama setiap hari.',
      severity: AlertSeverity.medium,
      createdAt: DateTime(2026, 5, 21, 9),
    ),
    AlertItem(
      id: 'alert-3',
      title: 'ASI dan rutinitas timbang',
      message: 'Jaga pola menyusu dan dokumentasikan hasil timbang harian.',
      severity: AlertSeverity.low,
      createdAt: DateTime(2026, 5, 20, 8, 15),
    ),
    AlertItem(
      id: 'alert-4',
      title: 'Kenaikan di bawah target',
      message: 'Kenaikan berat pada 14 Apr hanya 10 gram. Konsultasikan dengan tenaga medis jika berlanjut.',
      severity: AlertSeverity.high,
      createdAt: DateTime(2026, 4, 15, 9),
      resolved: true,
    ),
  ];

  static final notifications = <CareNotification>[
    CareNotification(
      id: 'notif-1',
      title: 'Pengingat timbang',
      message: 'Waktunya menimbang Aini Zhafira hari ini.',
      createdAt: DateTime(2026, 5, 24, 8, 0),
      channel: NotificationChannel.localReminder,
    ),
    CareNotification(
      id: 'notif-2',
      title: 'Berat naik sesuai target',
      message: 'Kenaikan harian terakhir 17 gram, berada di atas target minimal.',
      createdAt: DateTime(2026, 5, 23, 8, 30),
      channel: NotificationChannel.inApp,
      unread: false,
    ),
    CareNotification(
      id: 'notif-3',
      title: 'Data berat disimpan',
      message: 'Catatan timbang terbaru sudah masuk ke riwayat.',
      createdAt: DateTime(2026, 5, 22, 8, 5),
      channel: NotificationChannel.inApp,
      unread: false,
    ),
    CareNotification(
      id: 'notif-4',
      title: 'Pengingat aktif',
      message: 'Jadwal timbang harian aktif pukul 08:00.',
      createdAt: DateTime(2026, 5, 21, 7, 30),
      channel: NotificationChannel.localReminder,
      unread: false,
    ),
    CareNotification(
      id: 'notif-5',
      title: 'Minggu pertama selesai',
      message: 'Aini Zhafira telah melewati 7 hari pemantauan. Pertahankan rutinitas timbang.',
      createdAt: DateTime(2026, 4, 20, 9, 0),
      channel: NotificationChannel.inApp,
      unread: false,
    ),
  ];
}
