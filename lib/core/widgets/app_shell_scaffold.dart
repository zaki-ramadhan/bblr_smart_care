import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import '../navigation/app_tab.dart';
import '../theme/app_colors.dart';
import '../constants/app_icons.dart';
import '../../application/app_scope.dart';
import 'modals/app_confirm_dialog.dart';
import 'app_feedback.dart';

class AppShellScaffold extends StatelessWidget {
  const AppShellScaffold({
    super.key,
    required this.currentTab,
    required this.title,
    required this.subtitle,
    required this.body,
    this.floatingActionButton,
    this.appBarAction,
    this.showAlertAction = true,
  });

  final AppTab currentTab;
  final String title;
  final String subtitle;
  final Widget body;
  final Widget? floatingActionButton;
  final Widget? appBarAction;
  final bool showAlertAction;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (showAlertAction)
            IconButton(
              icon: const Icon(AppIcons.alertOutline),
              onPressed: () => Navigator.of(context).pushNamed('/alerts'),
            ),
          if (appBarAction != null) ...[
            appBarAction!,
            const SizedBox(width: 4),
          ],
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
              final confirmed = await AppConfirmDialog.show(
                context,
                title: 'Keluar dari akun?',
                message: 'Sesi Anda akan diakhiri. Anda perlu masuk kembali untuk mengakses aplikasi.',
                confirmLabel: 'Keluar',
                isDestructive: true,
              );

              if (confirmed && context.mounted) {
                final result = await AppScope.read(context).logout();
                if (context.mounted) {
                  if (result.isSuccess) {
                    await AppFeedback.showSuccess(context, result.message);
                  } else {
                    await AppFeedback.showError(context, result.message);
                  }
                }
              }
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: floatingActionButton,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF9FCFB), Color(0xFFF3FAF8)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
            children: [
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              body,
            ],
          ),
        ),
      ),
    );
  }
}
