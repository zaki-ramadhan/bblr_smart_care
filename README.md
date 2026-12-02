# BBLR Smart Care

**BBLR Smart Care** adalah aplikasi mobile berbasis **Flutter** yang dirancang untuk membantu orang tua dan admin pemantau dalam mengawasi pertumbuhan harian bayi dengan **Berat Badan Lahir Rendah (BBLR)** secara terstruktur. Aplikasi ini memadukan pencatatan berat badan harian, analisis tren grafik, peringatan dini berbasis aturan, pengingat terjadwal, edukasi video interaktif, pencatatan konsultasi, serta panel admin berbasis **Firebase** dan **Cloudinary**.

---

## Latar Belakang & Tujuan

Bayi BBLR memerlukan pemantauan berat badan yang konsisten untuk memastikan kenaikan berat harian berjalan sesuai target dan mendeteksi potensi masalah pertumbuhan sejak dini. **BBLR Smart Care** menyederhanakan proses tersebut dalam satu alur terpadu:

- **Bagi Orang Tua:** Mencatat berat badan harian dengan cepat, memantau grafik kenaikan berat, menerima pengingat dan peringatan otomatis, menonton materi edukasi perawatan, serta mendokumentasikan riwayat konsultasi.
- **Bagi Admin / Pemantau:** Memantau perkembangan data bayi pengguna, meninjau laporan konsultasi beserta ekspor data, serta mengelola konten edukasi video secara dinamis.

---

## Spesifikasi Singkat

- **Platform:** Android & iOS (Proyek multi-platform Flutter)
- **Bahasa Antarmuka:** Indonesia (`id_ID`, dengan dukungan fallback `en`)
- **Backend & Cloud:** Firebase Authentication, Cloud Firestore, Firebase Cloud Messaging (FCM), Cloudinary
- **State Management & Pola Data:** `InheritedNotifier` (`AppScope` + `AppController`) dengan abstraksi Repository (`CareRepository`, `ConsultationRepository`, `EducationRepository`)

---

## Fitur Utama

### 1. Autentikasi & Manajemen Peran (Role-Based Access)
- **Splash, Welcome, Login & Register:** Autentikasi akun menggunakan Firebase Authentication yang terhubung dengan profil pengguna di Cloud Firestore.
- **Pemisahan Peran Otomatis:** Pengarahan otomatis ke antarmuka **Orang Tua (`RootTabPage`)** atau **Panel Admin (`AdminShellPage`)** berdasarkan peran (`role`) pada profil pengguna.

### 2. Beranda & Pencatatan Berat Badan Harian
- **Dashboard Ringkasan:** Menampilkan berat badan terbaru, selisih kenaikan berat harian (*daily gain*), progres terhadap target berat badan, serta akses cepat ke materi edukasi.
- **Input & Riwayat Berat Badan:** Pencatatan berat badan harian lengkap dengan tanggal, waktu, catatan tambahan, serta riwayat yang dapat diperbarui.

### 3. Grafik Pertumbuhan
- **Visualisasi Tren Pertumbuhan:** Grafik interaktif menggunakan `fl_chart` untuk memantau pola kenaikan berat badan bayi secara berkala.

### 4. Pengingat, Peringatan Dini & Notifikasi
- **Pengingat Terjadwal:** Pengaturan jadwal pengingat penimbangan harian di perangkat menggunakan `flutter_local_notifications` dan `timezone` / `flutter_timezone`.
- **Peringatan Berbasis Aturan (*Alerts*):** Daftar peringatan dengan tingkat keparahan (*severity levels*) untuk membantu mengidentifikasi kondisi pertumbuhan yang perlu diperhatikan.
- **Pusat Notifikasi & Push Notification:** Kotak masuk notifikasi di dalam aplikasi serta integrasi `firebase_messaging` untuk sinkronisasi token perangkat.

### 5. Edukasi Kesehatan & Video Interaktif
- **Kategori & Daftar Materi Edukasi:** Materi edukasi perawatan bayi BBLR yang terorganisir berdasarkan kategori.
- **Pemutar Video & Cache Media:** Pemutaran video edukasi menggunakan `video_player` dan `chewie`, dilengkapi thumbnail video serta mekanisme cache lokal (`CloudinaryCacheManager`, `cached_network_image`, `flutter_cache_manager`) agar pemutaran ulang lebih cepat dan hemat kuota.

### 6. Konsultasi & Ekspor Laporan
- **Riwayat & Form Konsultasi:** Pencatatan laporan konsultasi dengan dukungan unggah gambar/lampiran (`image_picker`).
- **Ekspor Data ke Excel:** Pembuatan dan pembukaan dokumen laporan dalam format Excel (`.xlsx`) melalui paket `excel`, `path_provider`, dan `open_file`.

### 7. Panel Admin
- **Dashboard Admin:** Ringkasan data pemantauan pengguna dan aktivitas aplikasi.
- **Manajemen Pengguna & Detail Bayi:** Memantau daftar pengguna beserta detail profil dan riwayat perkembangan bayi.
- **Manajemen Konsultasi:** Meninjau dan mengelola laporan konsultasi dari orang tua.
- **Manajemen Edukasi:** Pengelolaan kategori dan CRUD video edukasi dengan unggah media langsung ke **Cloudinary**.

### 8. Profil & Informasi Aplikasi
- **Kelola Profil & Data Bayi:** Pembaruan profil orang tua, data bayi, serta ubah password akun.
- **Informasi & Privasi:** Halaman *Tentang Aplikasi* dan *Kebijakan Privasi*.

---

## Keunggulan Teknis & Arsitektur

- **Pemisahan Lapisan (*Layered & Feature-First Architecture*):** Kode dipisahkan secara jelas antara `application` (state/controller), `data` (model & repository), `features` (UI per fitur), `services` (integrasi eksternal & notifikasi), dan `core` (tema, konstanta, utilitas, widget reusable).
- **Abstraksi Sumber Data:** Implementasi `CareRepository` mendukung `FirebaseCareRepository` maupun `DummyCareRepository` untuk kebutuhan pengembangan dan pengujian terisolasi.
- **Skalabilitas Tampilan Responsif:** Penyesuaian skala teks otomatis menggunakan `ScaleSize` di level `MaterialApp` agar tampilan tetap proporsional di berbagai ukuran layar.
- **Optimasi Media:** Video dan gambar edukasi dari Cloudinary di-cache secara lokal untuk meningkatkan performa pemuatan.

---

## Tech Stack

| Lapisan | Teknologi / Paket |
|---|---|
| Framework & Bahasa | Flutter, Dart SDK (`^3.11.5`), Material UI, Font `Inter` (`google_fonts`) |
| State Management | `InheritedNotifier` (`AppScope`, `AppController`) |
| Backend & Cloud | `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_messaging` |
| Media & Storage Cloud | Cloudinary REST upload (`http`), `cloudinary_cache_manager` |
| Grafik & Pemilih Waktu | `fl_chart`, `calendar_date_picker2`, `day_night_time_picker`, `dropdown_button2` |
| Notifikasi | `flutter_local_notifications`, `flutter_timezone`, `timezone` |
| Video & Media Lokal | `video_player`, `chewie`, `get_thumbnail_video`, `cached_network_image`, `flutter_cache_manager`, `file_picker`, `image_picker` |
| Utilitas & Dokumen | `shared_preferences`, `intl`, `url_launcher`, `excel`, `path_provider`, `open_file`, `another_flushbar`, `panara_dialogs`, `page_transition` |

---

## Struktur Proyek

```text
lib/
├── application/        # AppController (state), AppScope (provider), dan AppActionResult
├── bootstrap/          # Inisialisasi aplikasi, konfigurasi bootstrap, dan seeder data
├── core/
│   ├── constants/      # Ikon, radius, dan spacing
│   ├── navigation/     # AppNavigator, AppRouter, dan definisi tab
│   ├── theme/          # Palet warna dan tema aplikasi
│   ├── utils/          # Utilitas penskalaan UI
│   └── widgets/        # Komponen UI reusable dan modal dialog
├── data/
│   ├── dummy/          # Data contoh untuk mode lokal/dummy
│   ├── models/         # BabyProfile, WeightEntry, AlertItem, ConsultationReport, EducationVideo, dll.
│   └── repositories/   # CareRepository, FirebaseCareRepository, ConsultationRepository, EducationRepository, dll.
├── features/
│   ├── admin/          # Dashboard admin, manajemen pengguna, detail bayi, dan konsultasi admin
│   ├── alerts/         # Daftar peringatan berbasis aturan
│   ├── auth/           # Welcome, Login, dan Register
│   ├── consultation/   # Halaman dan form konsultasi
│   ├── education/      # Kategori, daftar, detail, pemutar video, dan manajemen edukasi admin
│   ├── growth/         # Grafik pertumbuhan berat badan
│   ├── home/           # Beranda / Dashboard orang tua
│   ├── notifications/  # Pusat notifikasi dalam aplikasi
│   ├── profile/        # Profil akun, data bayi, ubah password, tentang, dan kebijakan privasi
│   ├── reminders/      # Pengaturan pengingat harian
│   ├── shared/         # Widget fitur bersama
│   ├── shell/          # Navigasi tab utama pengguna
│   ├── splash/         # Halaman pembuka aplikasi
│   └── weight/         # Input dan riwayat berat badan harian
├── services/           # CloudinaryService, cache manager, notifikasi lokal, FCM, dan upload notification
├── app.dart            # Root widget MaterialApp dan pemilihan halaman awal berbasis peran
└── main.dart           # Entry point aplikasi
```
