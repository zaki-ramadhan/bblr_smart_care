import 'package:flutter/material.dart';
import '../../../../application/app_scope.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/navigation/app_tab.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/app_shell_scaffold.dart';
import '../../../../core/widgets/app_surface_card.dart';
import '../../../../core/widgets/modals/app_confirm_dialog.dart';
import '../widgets/edit_profile_sheet.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.watch(context);
    final baby = controller.baby;
    final user = controller.userProfile;

    return AppShellScaffold(
      currentTab: AppTab.profile,
      title: 'Akun',
      subtitle: 'Kelola informasi akun dan data bayi Anda.',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header avatar + nama
          AppSurfaceCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppColors.primary100,
                  child: Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary700,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name.isNotEmpty ? user.name : 'Pengguna',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(user.email, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    user.role,
                    style: const TextStyle(
                      color: AppColors.primary700,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          Text('Informasi Akun', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          AppSurfaceCard(
            child: Column(
              children: [
                _InfoRow(icon: Icons.person_outline, label: 'Nama Lengkap', value: user.name),
                const Divider(height: 24),
                _InfoRow(icon: Icons.email_outlined, label: 'Email', value: user.email),
                const Divider(height: 24),
                _InfoRow(
                  icon: Icons.phone_outlined,
                  label: 'No. HP',
                  value: user.phone.isNotEmpty ? user.phone : 'Belum diisi',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => const EditProfileSheet(),
              ),
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('Edit Profil'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 44),
                textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ),

          if (baby != null && baby.hasIdentity) ...[
            const SizedBox(height: AppSpacing.lg),
            Text('Data Bayi', style: Theme.of(context).textTheme.titleMedium),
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
                        Text(baby.name, style: Theme.of(context).textTheme.titleMedium),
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
          ],

          const SizedBox(height: AppSpacing.lg),
          Text('Lainnya', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          AppSurfaceCard(
            child: _ActionTile(
              icon: Icons.logout_rounded,
              label: 'Keluar',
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
          ),

          const SizedBox(height: AppSpacing.xl),
          const Center(
            child: Text('v1.0.0', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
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
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.icon, required this.label, required this.onTap, this.color});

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
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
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
            Icon(Icons.chevron_right_rounded, color: color ?? AppColors.textMuted, size: 20),
          ],
        ),
      ),
    );
  }
}
