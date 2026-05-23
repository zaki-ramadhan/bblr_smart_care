import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../application/app_scope.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/navigation/app_tab.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/app_shell_scaffold.dart';
import '../../../../core/widgets/app_status_pill.dart';
import '../../../../core/widgets/app_surface_card.dart';
import '../../../../core/widgets/modals/app_confirm_dialog.dart';
import '../../../../data/models/alert_item.dart';

class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.watch(context);

    return AppShellScaffold(
      currentTab: AppTab.alert,
      title: 'Peringatan',
      subtitle:
          'Tampilkan alert yang penting saja agar ibu tidak dibanjiri notifikasi.',
      body: controller.alerts.isEmpty
          ? const AppEmptyState(
              title: 'Belum ada alert',
              description: 'Saat ini tidak ada peringatan yang perlu tindakan.',
            )
          : Column(
              children: controller.alerts.map((alert) {
                final color = switch (alert.severity) {
                  AlertSeverity.high => AppColors.tertiary700,
                  AlertSeverity.medium => AppColors.secondary700,
                  AlertSeverity.low => AppColors.primary700,
                };
                final background = switch (alert.severity) {
                  AlertSeverity.high => AppColors.tertiary100,
                  AlertSeverity.medium => AppColors.secondary100,
                  AlertSeverity.low => AppColors.primary50,
                };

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
                                alert.title,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            AppStatusPill(
                              label: alert.severity.name.toUpperCase(),
                              backgroundColor: background,
                              foregroundColor: color,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          alert.message,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          DateFormat(
                            'dd MMM yyyy, HH:mm',
                          ).format(alert.createdAt),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        if (!alert.resolved) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () async {
                                final confirmed = await AppConfirmDialog.show(
                                  context,
                                  title: 'Selesaikan alert?',
                                  message:
                                      'Alert ini akan ditandai selesai dan dipindah dari fokus utama.',
                                  confirmLabel: 'Selesaikan',
                                );
                                if (!confirmed || !context.mounted) {
                                  return;
                                }
                                final result = await controller.resolveAlert(
                                  alert.id,
                                );
                                if (!context.mounted) {
                                  return;
                                }
                                if (!result.isSuccess) {
                                  await AppFeedback.showError(
                                    context,
                                    result.message,
                                  );
                                  return;
                                }
                                await AppFeedback.showSuccess(
                                  context,
                                  result.message,
                                );
                              },
                              child: const Text('Tandai selesai'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
    );
  }
}
