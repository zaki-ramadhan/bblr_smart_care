import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../application/app_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_empty_state.dart';

/// Nomor WhatsApp konsultan (tanpa +, tanpa spasi).
const _kConsultantPhone = '6282129998145';

class ConsultationPage extends StatelessWidget {
  const ConsultationPage({super.key});

  String _buildTemplate(BuildContext context) {
    final user = AppScope.read(context).userProfile;
    final baby = AppScope.read(context).baby;

    final namaBayi = (baby?.name.isNotEmpty ?? false) ? baby!.name : '-';
    final namaOrtu = user.name.isNotEmpty ? user.name : '-';
    final usia = user.age != null ? '${user.age} tahun' : '-';
    final noHp = user.phone.isNotEmpty ? user.phone : '-';

    return 'Halo, saya ingin berkonsultasi mengenai kondisi bayi saya.\n\n'
        '*Identitas Orang Tua*\n'
        'Nama  : $namaOrtu\n'
        'Usia    : $usia\n'
        'No. HP : $noHp\n\n'
        '*Data Bayi*\n'
        'Nama Bayi : $namaBayi\n\n'
        'Mohon bantuannya. Terima kasih 🙏';
  }

  Future<void> _openWhatsApp(BuildContext context) async {
    final text = Uri.encodeComponent(_buildTemplate(context));
    final uri = Uri.parse('https://wa.me/$_kConsultantPhone?text=$text');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('WhatsApp tidak dapat dibuka.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AppScope.watch(context).userProfile;
    final baby = AppScope.watch(context).baby;
    final hasBaby = baby != null && baby.name.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Konsultasi'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Header card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.primary500,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.support_agent_rounded, color: Colors.white, size: 26),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Konsultasi via WhatsApp',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Hubungi tenaga kesehatan langsung',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          if (!hasBaby) ...[
            AppEmptyState(
              title: 'Data bayi belum ada',
              description: 'Lengkapi data bayi terlebih dahulu sebelum melakukan konsultasi.',
              actionLabel: 'Lengkapi Data Bayi',
              onAction: () => Navigator.of(context).pushNamed('/profile'),
            ),
          ] else ...[
            // Identitas yang akan dikirim
            Text('Identitas yang akan dikirim', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _IdentityRow(label: 'Nama Orang Tua', value: user.name.isNotEmpty ? user.name : '-'),
                  const Divider(height: 20),
                  _IdentityRow(
                    label: 'Usia',
                    value: user.age != null ? '${user.age} tahun' : 'Belum diisi',
                  ),
                  const Divider(height: 20),
                  _IdentityRow(
                    label: 'No. HP',
                    value: user.phone.isNotEmpty ? user.phone : 'Belum diisi',
                  ),
                  const Divider(height: 20),
                  _IdentityRow(label: 'Nama Bayi', value: baby.name),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Data di atas akan disertakan otomatis sebagai pesan pembuka di WhatsApp.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
            ),
            const SizedBox(height: 32),

            // Tombol WhatsApp
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _openWhatsApp(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
                ),
                icon: const Icon(Icons.chat_rounded, size: 20),
                label: const Text('Buka WhatsApp', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                '+62 821-2999-8145',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _IdentityRow extends StatelessWidget {
  const _IdentityRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted)),
        ),
        Expanded(
          flex: 3,
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
