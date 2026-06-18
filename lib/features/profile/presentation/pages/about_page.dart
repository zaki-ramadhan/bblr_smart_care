import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  static const routeName = '/about';

  @override
  Widget build(BuildContext context) {
    const textStyle = TextStyle(
      color: AppColors.textPrimary,
      fontSize: 16,
      height: 1.55,
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Tentang Aplikasi'),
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
            // Logo & App Name
            Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary500.withValues(alpha: 0.10),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Image.asset(
                      'assets/img/app-logo.png',
                      width: 80,
                      height: 80,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'BBLR Smart Care',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary900,
                        ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Versi 1.1.0+6',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Description Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Deskripsi Aplikasi',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary700,
                          fontSize: 18,
                        ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'BBLR Smart Care adalah aplikasi yang dirancang khusus untuk memantau dan memonitor perkembangan berat badan bayi dengan Berat Badan Lahir Rendah (BBLR) secara praktis dan terstruktur. Aplikasi ini bertujuan membantu orang tua memantau tren kenaikan berat badan bayi secara mandiri, memberikan notifikasi pengingat jadwal timbang, serta menyediakan modul edukasi kesehatan bayi BBLR.',
                    style: textStyle,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Aplikasi ini dikembangkan oleh Ria Herawati (CKR0220287) dari Universitas Bakti Husada Indonesia sebagai bagian dari komitmen dalam mendukung peningkatan derajat kesehatan anak di Indonesia.',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      height: 1.55,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Team / Advisor Section
            Text(
              'Tim Pengembang & Dosen Pembimbing',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary900,
                    fontSize: 18,
                  ),
            ),
            const SizedBox(height: 12),

            _TeamCard(
              name: 'Ria Herawati (CKR0220287)',
              role: 'Pengembang Aplikasi / Mahasiswa',
              institution: 'Universitas Bakti Husada Indonesia',
              icon: Icons.person_rounded,
              iconColor: AppColors.primary600,
            ),
            const SizedBox(height: 10),
            _TeamCard(
              name: 'Ns. Nanang Saprudin, S.Kep., M.Kep.',
              role: 'Dosen Pembimbing 1',
              institution: 'Universitas Bakti Husada Indonesia',
              icon: Icons.supervisor_account_rounded,
              iconColor: AppColors.secondary500,
            ),
            const SizedBox(height: 10),
            _TeamCard(
              name: 'Ns. Salis Miftahul Khoeriyah, S.Kep., M,Kep',
              role: 'Dosen Pembimbing 2',
              institution: 'Universitas Bakti Husada Indonesia',
              icon: Icons.supervisor_account_rounded,
              iconColor: AppColors.secondary500,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _TeamCard extends StatelessWidget {
  const _TeamCard({
    required this.name,
    required this.role,
    required this.institution,
    required this.icon,
    required this.iconColor,
  });

  final String name;
  final String role;
  final String institution;
  final IconData icon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        fontSize: 16,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  role,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  institution,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          // Small UBHI Logo
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.all(2.5),
            child: Image.asset(
              'assets/img/UBHI.png',
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}
