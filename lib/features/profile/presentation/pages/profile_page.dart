import 'package:flutter/material.dart';
import '../../../../application/app_scope.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/navigation/app_tab.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shell_scaffold.dart';
import '../widgets/profile_account_section.dart';
import '../widgets/profile_baby_section.dart';
import '../widgets/profile_other_section.dart';
import '../widgets/profile_user_card.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.watch(context);
    final isAdmin = controller.userProfile.role == 'Admin';

    return AppShellScaffold(
      currentTab: AppTab.profile,
      title: 'Akun',
      subtitle: 'Kelola informasi akun dan data bayi Anda.',
      showAlertAction: !isAdmin,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProfileUserCard(user: controller.userProfile),
          const SizedBox(height: AppSpacing.lg),
          ProfileAccountSection(user: controller.userProfile),
          const SizedBox(height: AppSpacing.lg),
          if (!isAdmin) ProfileBabySection(baby: controller.baby),
          if (!isAdmin) const SizedBox(height: AppSpacing.lg),
          ProfileOtherSection(isAdmin: isAdmin),
          const SizedBox(height: AppSpacing.xl),
          const Center(
            child: Text(
              'v1.0.2+4',
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
