import 'package:flutter/material.dart';
import '../../../../application/app_scope.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/navigation/app_tab.dart';
import '../../../../core/widgets/app_shell_scaffold.dart';
import '../../../../core/widgets/app_surface_card.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/modals/app_confirm_dialog.dart';
import '../../../../core/theme/app_colors.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.watch(context);
    final baby = controller.baby;

    return AppShellScaffold(
      currentTab: AppTab.profile,
      title: 'Profil Pengguna',
      subtitle: 'Informasi akun dan pengaturan aplikasi.',
      body: Column(
        children: [
          _buildUserInfo(context),
          const SizedBox(height: AppSpacing.lg),
          if (baby != null && baby.hasIdentity) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Data Bayi Aktif',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppSurfaceCard(
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: AppColors.primary100,
                    child: Icon(AppIcons.baby, color: AppColors.primary700),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          baby.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          '${baby.ageDays} hari • ${baby.categoryLabel}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Aksi Cepat',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppSurfaceCard(
            child: Column(
              children: [
                _buildActionTile(
                  context,
                  icon: Icons.logout_rounded,
                  title: 'Logout',
                  subtitle: 'Keluar dari sesi saat ini',
                  color: AppColors.danger,
                  onTap: () async {
                    final confirmed = await AppConfirmDialog.show(
                      context,
                      title: 'Keluar dari akun?',
                      message: 'Sesi Anda akan diakhiri. Anda perlu masuk kembali untuk mengakses aplikasi.',
                      confirmLabel: 'Keluar',
                      isDestructive: true,
                    );
                    if (!confirmed || !context.mounted) return;
                    final result = await controller.logout();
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
          const SizedBox(height: AppSpacing.xl),
          const Text(
            'v1.0.0',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildUserInfo(BuildContext context) {
    return AppSurfaceCard(
      child: Row(
        children: [
          const CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.primary600,
            child: Icon(AppIcons.person, color: Colors.white, size: 30),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ibu Aini', // Hardcoded for now, should come from user profile
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const Text(
                  'ibu.aini@example.com',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSpacing.xs),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Orang Tua',
                    style: TextStyle(
                      color: AppColors.primary700,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? color,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            Icon(icon, color: color ?? AppColors.primary700),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: color,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
