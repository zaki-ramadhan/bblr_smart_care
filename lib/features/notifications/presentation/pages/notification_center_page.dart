import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../application/app_scope.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/navigation/app_tab.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/app_loading_state.dart';
import '../../../../core/widgets/app_shell_scaffold.dart';
import '../../../../core/widgets/app_surface_card.dart';

class NotificationCenterPage extends StatelessWidget {
  const NotificationCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.watch(context);

    return AppShellScaffold(
      currentTab: AppTab.home,
      title: 'Notifikasi',
      subtitle: 'Riwayat semua notifikasi dari aplikasi.',
      appBarAction: TextButton(
        onPressed: controller.notifications.isEmpty
            ? null
            : () async {
                final result = await controller.markAllNotificationsRead();
                if (!context.mounted) return;
                if (!result.isSuccess) {
                  await AppFeedback.showError(context, result.message);
                  return;
                }
                await AppFeedback.showSuccess(context, result.message);
              },
        child: const Text('Tandai dibaca'),
      ),
      body: controller.isLoading && !controller.hasLoaded
          ? const AppLoadingState()
          : controller.hasLoadError && controller.notifications.isEmpty
              ? AppEmptyState(
                  title: 'Notifikasi belum siap',
                  description: controller.loadErrorMessage ??
                      'Riwayat notifikasi gagal dimuat.',
                  actionLabel: 'Coba lagi',
                  onAction: controller.retryLoad,
                )
              : controller.notifications.isEmpty
                  ? const AppEmptyState(
                      title: 'Belum ada notifikasi',
                      description:
                          'Riwayat notifikasi akan muncul di halaman ini.',
                    )
                  : Column(
                      children: controller.notifications.map((item) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: AppSurfaceCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                    ),
                                    if (item.unread)
                                      Container(
                                        width: 10,
                                        height: 10,
                                        decoration: const BoxDecoration(
                                          color: AppColors.primary500,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(item.message,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  DateFormat('dd MMM yyyy, HH:mm')
                                      .format(item.createdAt),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
    );
  }
}
