# BBLR Smart Care Foundation

## Visual direction

- Tone utama: tenang, klinis ringan, dan ramah ibu.
- Fokus UI: data berat badan, tren, pengingat, dan alert.
- Font family: Inter. Setup saat ini memakai `google_fonts` untuk bootstrap cepat. Sebelum rilis, pindahkan ke asset font lokal agar tidak bergantung pada fetch runtime.
- Icon: gunakan icon package saja. Saat ini shell memakai Material Symbols bawaan Flutter.

## Color palette

### Brand and semantic palette

| Role | Hex | Use |
| --- | --- | --- |
| Primary 900 | `#0A4D48` | heading kuat, aksen deep brand |
| Primary 700 | `#0F766E` | ikon utama, outline aktif, title highlight |
| Primary 600 | `#178A7F` | tombol primary, selected state |
| Primary 500 | `#23A595` | chart line utama, badge aksen |
| Primary 100 | `#D8F2EC` | indicator, soft highlight, chip |
| Primary 50 | `#F2FBF8` | background aksen lembut |
| Secondary 700 | `#B98B2E` | warning text, target emphasis |
| Secondary 500 | `#E8BF63` | accent target, reminder support |
| Secondary 100 | `#F8EDD0` | warning surface |
| Tertiary 700 | `#C75A52` | alert text, high severity |
| Tertiary 500 | `#E97C74` | danger accent |
| Tertiary 100 | `#FCE1DD` | alert background |
| Text Primary | `#17312D` | judul, angka, label inti |
| Text Secondary | `#56726B` | body text |
| Text Muted | `#7A938E` | hint, caption |
| Text On Dark | `#F8FCFB` | teks di tombol filled |
| Background | `#F7FBF9` | scaffold |
| Surface | `#FFFFFF` | cards, sheets |
| Surface Alt | `#EEF7F4` | field preview, neutral blocks |
| Border | `#D8E6E1` | outline card/input |
| Success | `#1D9A67` | kenaikan sehat |
| Warning | `#E7A93B` | target belum aman |
| Danger | `#E35D6A` | alert |
| Info | `#5C8DF6` | informasi sekunder |

### Button tokens

| Button | Background | Text/Icon | Border |
| --- | --- | --- | --- |
| Primary | `#178A7F` | `#F8FCFB` | none |
| Primary disabled | `#D8F2EC` | `#7A938E` | none |
| Secondary outline | transparent | `#0F766E` | `#178A7F` |
| Secondary filled | `#EEF7F4` | `#17312D` | none |
| Danger | `#E97C74` | `#F8FCFB` | none |
| Text/normal | transparent | `#0F766E` | none |

## Five main pages

1. Beranda
   Ringkasan berat terakhir, kenaikan harian, target, dan status pengingat.
2. Input Berat Badan
   Form tanggal, jam, berat badan, dan catatan opsional dengan validasi ketat.
3. Grafik Pertumbuhan
   Grafik 7/30/90 hari, baseline awal, berat terbaru, dan indikator target harian.
4. Pengingat
   Jadwal timbang, toggle aktif, mode notifikasi, dan status pengiriman terakhir.
5. Alert/Peringatan
   Alert berbasis aturan, severity, alasan singkat, dan langkah tindak lanjut.

## Recommended package set

| Package | Status | Purpose |
| --- | --- | --- |
| `fl_chart` | dipakai | grafik pertumbuhan |
| `calendar_date_picker2` | dipakai | date picker lebih rapi dari default |
| `day_night_time_picker` | dipakai | picker jam yang lebih jelas di mobile |
| `intl` | dipakai | format tanggal, jam, angka gram |
| `shared_preferences` | dipakai | cache ringan seperti jam reminder terakhir dan preferensi lokal |
| `another_flushbar` | dipakai | feedback sukses/gagal yang lebih fleksibel |
| `panara_dialogs` | dipakai | dialog konfirmasi yang lebih rapi |
| `firebase_core` | dipakai | bootstrap Firebase |
| `firebase_auth` | siap | jika nanti ada login admin/ibu |
| `cloud_firestore` | dipakai | data berat, reminder, alert, inbox |
| `firebase_messaging` | dipakai | push notification di luar aplikasi |
| `flutter_local_notifications` | dipakai | pengingat lokal terjadwal |
| `flutter_timezone` | dipakai | timezone device untuk schedule |
| `timezone` | dipakai | zoned scheduling yang konsisten |
| `google_fonts` | sementara | bootstrap font Inter |

## Firebase foundation

### Suggested collections

- `users`
  Data ibu/admin, role, token device, preferensi notifikasi.
- `babies`
  Data bayi, tanggal lahir, status BBLR, target gram harian.
- `weight_entries`
  Satu dokumen per sesi timbang: `babyId`, `measuredAt`, `weightGram`, `note`, `createdBy`.
- `reminder_settings`
  Jadwal aktif per bayi/user: `time`, `timezone`, `enabled`, `repeatDaily`.
- `alerts`
  Alert terhitung: `type`, `severity`, `triggeredAt`, `resolvedAt`, `message`.
- `notification_inbox`
  Riwayat notifikasi untuk tampilan di dalam aplikasi.

## Notification architecture

- In-app notification:
  Render dari `notification_inbox` + feedback lokal via `another_flushbar`.
- Out-of-app push:
  `firebase_messaging` untuk broadcast atau targeted push dari backend.
- Out-of-app scheduled reminder:
  `flutter_local_notifications` + `timezone` untuk reminder harian di device.

### Important constraints

- Pengingat terjadwal bisa tetap tampil saat app tidak dibuka.
- Jangan andalkan kode Dart yang harus aktif di background hanya untuk menghitung jadwal berikutnya.
- Jika aturan alert harus dihitung dari data baru, hitung di backend/Firebase function atau saat data ditulis, lalu kirim push/inbox dari sana.
- Setelah device reboot, jadwal perlu dipastikan ter-registrasi ulang sesuai dukungan platform dan konfigurasi plugin.
- Sebelum rilis Android 13+, siapkan permission flow notifikasi dan cek kebijakan exact alarm bila benar-benar perlu jadwal presisi.
- Simpan token FCM Android per device agar push ke aplikasi yang di-close atau terminate bisa ditargetkan dengan benar.

## First commit hygiene

File sensitif yang tidak boleh ikut commit:

- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist`
- `macos/Runner/GoogleService-Info.plist`
- `lib/firebase_options.dart`
- `android/key.properties`
- `*.jks`, `*.keystore`, `*.p12`
- `.env`, `.env.*`
- service account JSON apa pun

## Next implementation order

1. Finalkan `applicationId` dan bundle identifier.
2. Jalankan `flutterfire configure` setelah project Firebase final.
3. Implement form input berat badan dan model Firestore.
4. Implement reminder scheduling + permission flow.
5. Implement rule engine alert dari berat harian.
