import 'package:flutter/material.dart';
import '../../../../application/app_scope.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/app_surface_card.dart';
import '../../../../core/widgets/modals/app_confirm_dialog.dart';

import '../pages/about_page.dart';
import '../pages/privacy_policy_page.dart';

class ProfileOtherSection extends StatelessWidget {
  const ProfileOtherSection({super.key, this.isAdmin = false});

  final bool isAdmin;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Lainnya', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        AppSurfaceCard(
          child: Column(
            children: [
              _ActionTile(
                icon: Icons.play_lesson_rounded,
                label: isAdmin ? 'Manajemen Edukasi Digital' : 'Edukasi Digital',
                onTap: () => Navigator.of(context).pushNamed(
                  isAdmin ? '/admin/education' : '/education',
                ),
              ),
              if (!isAdmin) ...[
                const Divider(height: 1),
                _ActionTile(
                  icon: Icons.support_agent_rounded,
                  label: 'Konsultasi',
                  onTap: () => Navigator.of(context).pushNamed('/consultation'),
                ),
              ],
              const Divider(height: 1),
              _ActionTile(
                icon: Icons.info_outline_rounded,
                label: 'Tentang Aplikasi',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AboutPage(),
                  ),
                ),
              ),
              const Divider(height: 1),
              _ActionTile(
                icon: Icons.security_rounded,
                label: 'Kebijakan Privasi',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const PrivacyPolicyPage(),
                  ),
                ),
              ),
              const Divider(height: 1),
              _ActionTile(
                icon: Icons.logout_rounded,
                label: 'Keluar',
                color: AppColors.danger,
                onTap: () async {
                  final confirmed = await AppConfirmDialog.show(
                    context,
                    title: 'Keluar dari akun?',
                    message:
                        'Sesi Anda akan diakhiri. Anda perlu masuk kembali untuk mengakses aplikasi.',
                    confirmLabel: 'Keluar',
                    isDestructive: true,
                  );
                  if (!confirmed || !context.mounted) return;
                  final result = await AppScope.read(context).logout();
                  if (context.mounted) {
                    if (result.isSuccess) {
                      await AppFeedback.showSuccess(context, result.message);
                    } else {
                      await AppFeedback.showError(context, result.message);
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Row(
          children: [
            Icon(icon, color: color ?? AppColors.primary700, size: 20),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: color ?? AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                color: color ?? AppColors.textMuted, size: 20),
          ],
        ),
      ),
    );
  }
}
