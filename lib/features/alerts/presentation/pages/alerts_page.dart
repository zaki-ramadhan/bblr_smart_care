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
import '../../../../core/widgets/app_status_pill.dart';
import '../../../../core/widgets/app_surface_card.dart';
import '../../../../core/widgets/modals/app_confirm_dialog.dart';
import '../../../../data/models/alert_item.dart';

class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.watch(context);
    final activeAlerts = controller.alerts
        .where((item) => !item.resolved)
        .toList();
    final hasWeightData = controller.entries.isNotEmpty;

    return AppShellScaffold(
      currentTab: AppTab.home,
      title: 'Peringatan',
      subtitle:
          'Tampilkan alert yang penting saja agar ibu tidak dibanjiri notifikasi.',
      body: controller.isLoading && !controller.hasLoaded
          ? const AppLoadingState()
          : controller.hasLoadError && controller.alerts.isEmpty
          ? AppEmptyState(
              title: 'Data gagal dimuat',
              description:
                  'Terjadi masalah saat memuat peringatan. Periksa koneksi internet Anda lalu coba lagi.',
              actionLabel: 'Muat Ulang',
              onAction: controller.retryLoad,
            )
          : controller.alerts.isEmpty
          ? AppEmptyState(
              title: hasWeightData
                  ? 'Tidak ada peringatan'
                  : 'Belum ada data peringatan',
              description: hasWeightData
                  ? 'Semua kondisi bayi saat ini terpantau aman. Halaman ini akan menampilkan peringatan bila ada kondisi yang perlu diperhatikan.'
                  : 'Sistem belum punya data timbang yang cukup untuk membuat peringatan. Catat timbang pertama agar pemantauan bisa dimulai.',
              actionLabel: hasWeightData ? null : 'Catat Timbangan Pertama',
              onAction: hasWeightData
                  ? null
                  : () {
                      Navigator.of(context).pop();
                      controller.setTab(AppTab.weight);
                    },
            )
          : Column(
              children: [
                if (activeAlerts.isNotEmpty) ...[
                  _AlertHeroCard(alert: activeAlerts.first),
                  const SizedBox(height: AppSpacing.md),
                ],
                ...controller.alerts.map(
                  (alert) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _AlertListCard(
                      alert: alert,
                      onResolve: alert.resolved
                          ? null
                          : () => _resolveAlert(context, alert.id),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _resolveAlert(BuildContext context, String alertId) async {
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'Selesaikan alert?',
      message: 'Alert ini akan ditandai selesai dan dipindah dari fokus utama.',
      confirmLabel: 'Selesaikan',
    );
    if (!confirmed || !context.mounted) {
      return;
    }

    final result = await AppScope.read(context).resolveAlert(alertId);
    if (!context.mounted) {
      return;
    }

    if (!result.isSuccess) {
      await AppFeedback.showError(context, result.message);
      return;
    }
    await AppFeedback.showSuccess(context, result.message);
  }
}

class _AlertHeroCard extends StatelessWidget {
  const _AlertHeroCard({required this.alert});

  final AlertItem alert;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      child: Column(
        children: [
          const Icon(AppIcons.alert, size: 88, color: AppColors.tertiary500),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Perhatian!',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(color: AppColors.tertiary700),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            alert.title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            alert.message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.tertiary100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Pastikan bayi mendapatkan asupan yang cukup dan lakukan penimbangan secara rutin.',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.tertiary700),
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertListCard extends StatelessWidget {
  const _AlertListCard({required this.alert, required this.onResolve});

  final AlertItem alert;
  final Future<void> Function()? onResolve;

  @override
  Widget build(BuildContext context) {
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

    return AppSurfaceCard(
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
                label: alert.resolved
                    ? 'SELESAI'
                    : alert.severity.name.toUpperCase(),
                backgroundColor: background,
                foregroundColor: color,
                fontSize: 9.5,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            alert.message,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateFormat('dd MMM yyyy, HH:mm').format(alert.createdAt),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
              if (onResolve != null)
                TextButton(
                  onPressed: onResolve,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Tandai selesai',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
