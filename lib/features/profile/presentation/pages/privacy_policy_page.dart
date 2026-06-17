import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  static const routeName = '/privacy';

  @override
  Widget build(BuildContext context) {
    const headingStyle = TextStyle(
      fontWeight: FontWeight.w800,
      color: AppColors.textPrimary,
      fontSize: 18,
    );
    const bodyStyle = TextStyle(
      color: AppColors.textPrimary,
      height: 1.55,
      fontSize: 16,
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Kebijakan Privasi'),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Color(0xFFF3FAF8)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          children: [
            Text(
              'Kebijakan Privasi BBLR Smart Care',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary900,
                    fontSize: 24,
                  ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Versi 1.0.3+5 • Terakhir Diperbarui: 17 Juni 2026',
              style: TextStyle(
                color: AppColors.textMuted,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'BBLR Smart Care berkomitmen tinggi untuk menjaga keamanan dan kerahasiaan informasi perkembangan kesehatan bayi Anda. Halaman ini menjelaskan kebijakan kami terkait pengumpulan, penggunaan, penyimpanan, dan perlindungan informasi Anda.',
              style: bodyStyle.copyWith(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 20),

            _buildSection(
              title: '1. Pendahuluan',
              content: 'Aplikasi BBLR Smart Care dikembangkan untuk membantu orang tua memantau berat badan bayi dengan riwayat Berat Badan Lahir Rendah (BBLR). Seluruh data yang dimasukkan ke aplikasi ditujukan untuk membantu pemantauan mandiri secara praktis dan mempermudah konsultasi dengan tenaga medis.',
              headingStyle: headingStyle,
              bodyStyle: bodyStyle,
            ),
            _buildSection(
              title: '2. Informasi yang Kami Kumpulkan',
              content: 'Untuk memastikan aplikasi berfungsi dengan baik, kami memproses data berikut:',
              bulletPoints: const [
                'Data Profil Bayi: Nama, tanggal lahir, jenis kelamin, berat badan awal, panjang badan, dan riwayat klinis singkat.',
                'Catatan Timbang: Log kenaikan berat badan harian atau mingguan yang diinput oleh Anda.',
                'Pengaturan Pengingat: Waktu alarm pengingat kontrol rutin atau timbang mingguan.',
                'Data Akun (Bagi Akun Terdaftar): Alamat email, nama orang tua, usia orang tua, riwayat kehamilan (paritas, jarak kehamilan, riwayat prematur), dan kata sandi terenkripsi.',
              ],
              headingStyle: headingStyle,
              bodyStyle: bodyStyle,
            ),
            _buildSection(
              title: '3. Penggunaan Data',
              content: 'Kami menggunakan informasi Anda secara terbatas untuk tujuan:',
              bulletPoints: const [
                'Membuat grafik kenaikan berat badan mingguan bayi Anda.',
                'Mengirimkan notifikasi alarm timbang di perangkat Anda secara lokal.',
                'Menghitung rata-rata kenaikan berat badan mingguan dan memberikan status indikator.',
                'Memungkinkan Anda mengekspor log data timbang dalam bentuk file dokumen Excel (.xlsx) untuk laporan dokter.',
              ],
              headingStyle: headingStyle,
              bodyStyle: bodyStyle,
            ),
            _buildSection(
              title: '4. Penyimpanan dan Keamanan Data',
              content: 'Kami menerapkan standar keamanan terbaik untuk melindungi data Anda:',
              bulletPoints: const [
                'Mode Tamu (Tanpa Login): Seluruh data perkembangan bayi disimpan secara lokal pada perangkat Anda dan tidak akan diunggah ke cloud storage.',
                'Mode Akun Terdaftar: Data Anda disinkronkan dengan aman ke Firebase Cloud Database menggunakan protokol enkripsi.',
                'Kami tidak akan membagikan, menjual, atau mendistribusikan data medis pribadi Anda dan bayi Anda kepada pihak ketiga mana pun.',
              ],
              headingStyle: headingStyle,
              bodyStyle: bodyStyle,
            ),
            _buildSection(
              title: '5. Hak Pengguna',
              content: 'Anda berhak untuk mengakses, mengubah, memperbarui, atau menghapus data perkembangan bayi Anda kapan saja melalui antarmuka aplikasi. Jika Anda menggunakan mode terdaftar dan ingin menghapus seluruh akun dan data secara permanen dari server cloud, Anda dapat menghubungi kami.',
              headingStyle: headingStyle,
              bodyStyle: bodyStyle,
            ),
            _buildSection(
              title: '6. Kontak Kami',
              content: 'Jika Anda memiliki pertanyaan seputar Kebijakan Privasi ini atau pengelolaan data di aplikasi BBLR Smart Care, silakan hubungi pengembang:',
              bulletPoints: const [
                'Nama: Ria Herawati (CKR0220287)',
                'Institusi: Universitas Bakti Husada Indonesia (UBHI)',
                'Email: riaherawati.ubhi@gmail.com',
              ],
              headingStyle: headingStyle,
              bodyStyle: bodyStyle,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required TextStyle headingStyle,
    required TextStyle bodyStyle,
    String? content,
    List<String>? bulletPoints,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: headingStyle),
          const SizedBox(height: 8),
          if (content != null) Text(content, style: bodyStyle),
          if (bulletPoints != null) ...[
            if (content != null) const SizedBox(height: 8),
            for (final point in bulletPoints)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('•  ', style: bodyStyle.copyWith(fontWeight: FontWeight.bold)),
                    Expanded(
                      child: Text(point, style: bodyStyle),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
