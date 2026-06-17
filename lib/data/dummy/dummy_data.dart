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

  static final weightEntries = <WeightEntry>[
    // Minggu 1 (April 21 - April 27)
    WeightEntry(id: 'w-01', measuredAt: DateTime(2026, 4, 21, 8), weightGram: 2700, note: 'Pemantauan hari ke-1.'),
    WeightEntry(id: 'w-02', measuredAt: DateTime(2026, 4, 22, 8), weightGram: 2715, note: 'Kondisi baik, ASI lancar.'),
    WeightEntry(id: 'w-03', measuredAt: DateTime(2026, 4, 23, 8), weightGram: 2710, note: 'Menyusu aktif.'),
    WeightEntry(id: 'w-04', measuredAt: DateTime(2026, 4, 24, 8), weightGram: 2730, note: 'Berat stabil.'),
    WeightEntry(id: 'w-05', measuredAt: DateTime(2026, 4, 25, 8), weightGram: 2745, note: 'Tidur nyenyak.'),
    WeightEntry(id: 'w-06', measuredAt: DateTime(2026, 4, 26, 8), weightGram: 2760, note: 'Refleks hisap bagus.'),
    WeightEntry(id: 'w-07', measuredAt: DateTime(2026, 4, 27, 8), weightGram: 2780, note: 'Evaluasi akhir Minggu 1.'),

    // Minggu 2 (April 28 - May 4)
    WeightEntry(id: 'w-08', measuredAt: DateTime(2026, 4, 28, 8), weightGram: 2795, note: 'Awal Minggu 2.'),
    WeightEntry(id: 'w-09', measuredAt: DateTime(2026, 4, 29, 8), weightGram: 2790, note: 'Nafsu makan sedikit menurun.'),
    WeightEntry(id: 'w-10', measuredAt: DateTime(2026, 4, 30, 8), weightGram: 2780, note: 'Pemantauan ketat.'),
    WeightEntry(id: 'w-11', measuredAt: DateTime(2026, 5, 1, 8), weightGram: 2775, note: 'Berat sedikit turun.'),
    WeightEntry(id: 'w-12', measuredAt: DateTime(2026, 5, 2, 8), weightGram: 2790, note: 'Mulai membaik.'),
    WeightEntry(id: 'w-13', measuredAt: DateTime(2026, 5, 3, 8), weightGram: 2810, note: 'ASI lebih sering.'),
    WeightEntry(id: 'w-14', measuredAt: DateTime(2026, 5, 4, 8), weightGram: 2835, note: 'Evaluasi akhir Minggu 2.'),

    // Minggu 3 (May 5 - May 11)
    WeightEntry(id: 'w-15', measuredAt: DateTime(2026, 5, 5, 8), weightGram: 2850, note: 'Awal Minggu 3.'),
    WeightEntry(id: 'w-16', measuredAt: DateTime(2026, 5, 6, 8), weightGram: 2870, note: 'Sangat aktif.'),
    WeightEntry(id: 'w-17', measuredAt: DateTime(2026, 5, 7, 8), weightGram: 2895, note: 'Kenaikan bagus.'),
    WeightEntry(id: 'w-18', measuredAt: DateTime(2026, 5, 8, 8), weightGram: 2920, note: 'Peningkatan berat badan signifikan.'),
    WeightEntry(id: 'w-19', measuredAt: DateTime(2026, 5, 9, 8), weightGram: 2950, note: 'Pemberian ASI lancar.'),
    WeightEntry(id: 'w-20', measuredAt: DateTime(2026, 5, 10, 8), weightGram: 2980, note: 'Perkembangan optimal.'),
    WeightEntry(id: 'w-21', measuredAt: DateTime(2026, 5, 11, 8), weightGram: 3015, note: 'Evaluasi akhir Minggu 3.'),

    // Minggu 4 (May 12 - May 18)
    WeightEntry(id: 'w-22', measuredAt: DateTime(2026, 5, 12, 8), weightGram: 3030, note: 'Awal Minggu 4.'),
    WeightEntry(id: 'w-23', measuredAt: DateTime(2026, 5, 13, 8), weightGram: 3020, note: 'Sedikit demam pasca imunisasi.'),
    WeightEntry(id: 'w-24', measuredAt: DateTime(2026, 5, 14, 8), weightGram: 3015, note: 'Pemantauan suhu tubuh.'),
    WeightEntry(id: 'w-25', measuredAt: DateTime(2026, 5, 15, 8), weightGram: 3040, note: 'Mulai aktif kembali.'),
    WeightEntry(id: 'w-26', measuredAt: DateTime(2026, 5, 16, 8), weightGram: 3070, note: 'Pemulihan pasca demam.'),
    WeightEntry(id: 'w-27', measuredAt: DateTime(2026, 5, 17, 8), weightGram: 3105, note: 'Kenaikan berat kembali.'),
    WeightEntry(id: 'w-28', measuredAt: DateTime(2026, 5, 18, 8), weightGram: 3150, note: 'Evaluasi akhir pemantauan.'),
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
      title: 'Kenaikan berat di bawah target',
      message: 'Minggu ke-4 mengalami penurunan sebesar 70 gram. Silakan hubungi dokter atau bidan.',
      severity: AlertSeverity.high,
      createdAt: DateTime(2026, 5, 18, 9),
    ),
    AlertItem(
      id: 'alert-2',
      title: 'Kenaikan berat sangat baik',
      message: 'Minggu ke-3 mengalami kenaikan sebesar 180 gram, pulih dari penurunan sebelumnya.',
      severity: AlertSeverity.low,
      createdAt: DateTime(2026, 5, 8, 9),
    ),
    AlertItem(
      id: 'alert-3',
      title: 'Perhatian: Berat badan menurun',
      message: 'Minggu ke-2 berat badan bayi turun 30 gram dari awal minggu.',
      severity: AlertSeverity.high,
      createdAt: DateTime(2026, 5, 1, 9),
    ),
    AlertItem(
      id: 'alert-4',
      title: 'Awal pemantauan timbang',
      message: 'Minggu ke-1 kenaikan awal 30 gram. Tetap jaga pola menyusu.',
      severity: AlertSeverity.medium,
      createdAt: DateTime(2026, 4, 24, 9),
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
      title: 'Grafik menunjukkan penurunan',
      message: 'Berat badan Aini Zhafira terdeteksi menurun di akhir minggu ke-4.',
      createdAt: DateTime(2026, 5, 18, 8, 30),
      channel: NotificationChannel.inApp,
      unread: false,
    ),
    CareNotification(
      id: 'notif-3',
      title: 'Kenaikan berat berhasil',
      message: 'Aini Zhafira menunjukkan tren kenaikan berat yang bagus di minggu ke-3.',
      createdAt: DateTime(2026, 5, 8, 8, 5),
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
      title: 'Demam teratasi',
      message: 'Pemantauan dilanjutkan setelah pulih dari pasca demam.',
      createdAt: DateTime(2026, 5, 18, 9, 0),
      channel: NotificationChannel.inApp,
      unread: false,
    ),
  ];
}
