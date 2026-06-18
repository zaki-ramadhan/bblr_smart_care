import 'package:flutter/material.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_surface_card.dart';
import '../../../../data/models/user_profile.dart';
import 'change_password_sheet.dart';
import 'edit_profile_sheet.dart';

class ProfileAccountSection extends StatelessWidget {
  const ProfileAccountSection({super.key, required this.user});

  final UserProfile user;

  void _showSheet(BuildContext context, Widget sheet) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => sheet,
    );
  }

  @override
  Widget build(BuildContext context) {
    final showParentFields = user.role != 'Admin';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Informasi Akun', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        AppSurfaceCard(
          child: Column(
            children: [
              _InfoRow(
                icon: Icons.person_outline,
                label: 'Nama Lengkap',
                value: user.name,
              ),
              if (user.username.isNotEmpty) ...[
                const Divider(height: 24),
                _InfoRow(
                  icon: Icons.account_circle_outlined,
                  label: 'Username',
                  value: user.username,
                ),
              ],
              const Divider(height: 24),
              _InfoRow(
                icon: Icons.email_outlined,
                label: 'Email',
                value: user.email.isNotEmpty ? user.email : 'Belum diisi',
              ),
              const Divider(height: 24),
              _InfoRow(
                icon: Icons.phone_outlined,
                label: 'No. HP',
                value: user.phone.isNotEmpty ? user.phone : 'Belum diisi',
              ),
              const Divider(height: 24),
              _InfoRow(
                icon: Icons.cake_outlined,
                label: 'Usia',
                value: user.age != null ? '${user.age} tahun' : 'Belum diisi',
              ),
              if (showParentFields) ...[
                const Divider(height: 24),
                _InfoRow(
                  icon: Icons.family_restroom_outlined,
                  label: 'Paritas',
                  value: _formatCountValue(
                    user.parity,
                    suffix: 'kali persalinan',
                  ),
                ),
                const Divider(height: 24),
                _InfoRow(
                  icon: Icons.timeline_outlined,
                  label: 'Jarak kehamilan',
                  value: _formatCountValue(
                    user.pregnancyInterval,
                    suffix: 'bulan',
                  ),
                ),
                const Divider(height: 24),
                _InfoRow(
                  icon: Icons.baby_changing_station_outlined,
                  label: 'Riwayat prematur',
                  value: _formatCountValue(user.prematureHistory),
                ),
                const Divider(height: 24),
                _InfoRow(
                  icon: Icons.diversity_3_outlined,
                  label: 'Riwayat kehamilan ganda',
                  value: _formatCountValue(user.multiplePregnancyHistory),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _showSheet(context, const EditProfileSheet()),
            label: const Text('Edit Profil'),
            style: FilledButton.styleFrom(
              textStyle: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Keamanan', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        AppSurfaceCard(
          child: _InfoRow(
            icon: Icons.lock_outline,
            label: 'Password',
            value: '••••••••',
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _showSheet(context, const ChangePasswordSheet()),
            icon: const Icon(Icons.lock_reset_rounded),
            label: const Text('Ganti Password'),
            style: FilledButton.styleFrom(
              textStyle: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
      ],
    );
  }

  String _formatCountValue(String rawValue, {String suffix = 'kali'}) {
    final value = rawValue.trim();
    if (value.isEmpty || value == 'Belum diisi') {
      return 'Belum diisi';
    }
    if (RegExp(r'^\d+$').hasMatch(value)) {
      return '$value $suffix';
    }
    return value;
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primary50,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: AppColors.primary600),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: AppColors.textPrimary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
