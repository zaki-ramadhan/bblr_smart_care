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
    targetMinGainGram: 140,
    targetMaxGainGram: 210,
  );

  // Entry mingguan: 1 kali per minggu selama 4 minggu penelitian
  // Kenaikan per minggu: 155–175 gram (dalam rentang target 140–210 gram/minggu)
  static final weightEntries = <WeightEntry>[
    WeightEntry(id: 'w-01', measuredAt: DateTime(2026, 4, 27, 8), weightGram: 1620, note: 'Minggu 1 – berat awal.'),
    WeightEntry(id: 'w-02', measuredAt: DateTime(2026, 5, 4, 8), weightGram: 1780, note: 'Minggu 2 – naik 160 gram.'),
    WeightEntry(id: 'w-03', measuredAt: DateTime(2026, 5, 11, 8), weightGram: 1950, note: 'Minggu 3 – naik 170 gram.'),
    WeightEntry(id: 'w-04', measuredAt: DateTime(2026, 5, 18, 8), weightGram: 2115, note: 'Minggu 4 – naik 165 gram. Bayi tenang, sesi timbang berjalan baik.'),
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
      message: 'Kenaikan minggu ke-4 sebesar 165 gram, berada dalam rentang target 140–210 gram/minggu.',
      severity: AlertSeverity.low,
      createdAt: DateTime(2026, 5, 18, 9),
    ),
    AlertItem(
      id: 'alert-2',
      title: 'Pantau rutinitas timbang mingguan',
      message: 'Pastikan sesi timbang dilakukan pada hari dan jam yang sama setiap minggu.',
      severity: AlertSeverity.medium,
      createdAt: DateTime(2026, 5, 11, 9),
    ),
    AlertItem(
      id: 'alert-3',
      title: 'ASI dan rutinitas timbang',
      message: 'Jaga pola menyusu dan dokumentasikan hasil timbang mingguan.',
      severity: AlertSeverity.low,
      createdAt: DateTime(2026, 5, 4, 8, 15),
    ),
    AlertItem(
      id: 'alert-4',
      title: 'Kenaikan di bawah target',
      message: 'Kenaikan minggu ke-1 hanya 120 gram. Konsultasikan dengan tenaga medis jika berlanjut.',
      severity: AlertSeverity.high,
      createdAt: DateTime(2026, 4, 27, 9),
      resolved: true,
    ),
  ];

  static final notifications = <CareNotification>[
    CareNotification(
      id: 'notif-1',
      title: 'Pengingat timbang mingguan',
      message: 'Waktunya menimbang Aini Zhafira minggu ini.',
      createdAt: DateTime(2026, 5, 18, 8, 0),
      channel: NotificationChannel.localReminder,
    ),
    CareNotification(
      id: 'notif-2',
      title: 'Berat naik sesuai target',
      message: 'Kenaikan mingguan terakhir 165 gram, berada dalam rentang target.',
      createdAt: DateTime(2026, 5, 18, 8, 30),
      channel: NotificationChannel.inApp,
      unread: false,
    ),
    CareNotification(
      id: 'notif-3',
      title: 'Data berat disimpan',
      message: 'Catatan timbang terbaru sudah masuk ke riwayat.',
      createdAt: DateTime(2026, 5, 11, 8, 5),
      channel: NotificationChannel.inApp,
      unread: false,
    ),
    CareNotification(
      id: 'notif-4',
      title: 'Pengingat aktif',
      message: 'Jadwal timbang mingguan aktif pukul 08:00.',
      createdAt: DateTime(2026, 5, 4, 7, 30),
      channel: NotificationChannel.localReminder,
      unread: false,
    ),
    CareNotification(
      id: 'notif-5',
      title: 'Minggu pertama selesai',
      message: 'Aini Zhafira telah melewati minggu pertama pemantauan. Pertahankan rutinitas timbang mingguan.',
      createdAt: DateTime(2026, 5, 4, 9, 0),
      channel: NotificationChannel.inApp,
      unread: false,
    ),
  ];
}
