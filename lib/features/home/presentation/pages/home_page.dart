import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../application/app_scope.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/navigation/app_navigator.dart';
import '../../../../core/navigation/app_tab.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_action_card.dart';
import '../../../../core/widgets/app_metric_card.dart';
import '../../../../core/widgets/app_shell_scaffold.dart';
import '../../../../core/widgets/app_status_pill.dart';
import '../../../../core/widgets/app_surface_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.watch(context);
    final baby = controller.baby;
    final latestEntry = controller.latestEntry;

    if (controller.isLoading || baby == null || latestEntry == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final latestDate = DateFormat('dd MMM yyyy').format(latestEntry.measuredAt);
    final gainLabel = controller.latestGainGram >= 0
        ? '+${controller.latestGainGram} gram'
        : '${controller.latestGainGram} gram';

    return AppShellScaffold(
      currentTab: AppTab.home,
      title: 'BBLR Smart Care',
      subtitle:
          'Monitoring harian berat badan bayi BBLR dengan alur yang sederhana.',
      body: Column(
        children: [
          AppSurfaceCard(
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.primary100,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    AppIcons.baby,
                    color: AppColors.primary700,
                    size: 34,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        baby.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Usia ${baby.ageDays} hari',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 8),
                      AppStatusPill(
                        label: baby.categoryLabel,
                        backgroundColor: AppColors.primary50,
                        foregroundColor: AppColors.primary700,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: AppMetricCard(
                  label: 'Berat terakhir',
                  value: '${latestEntry.weightGram} gram',
                  caption: latestDate,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppMetricCard(
                  label: 'Kenaikan harian',
                  value: gainLabel,
                  caption: 'Target ${baby.targetRangeLabel}',
                  valueColor: AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppActionCard(
            icon: AppIcons.weight,
            title: 'Tambah data timbang',
            subtitle: 'Masuk ke form input berat badan harian.',
            onTap: () => AppNavigator.goToTab(
              context,
              from: AppTab.home,
              target: AppTab.weight,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppActionCard(
            icon: AppIcons.chart,
            title: 'Lihat grafik pertumbuhan',
            subtitle: 'Pantau tren 7, 30, dan 90 hari.',
            onTap: () => AppNavigator.goToTab(
              context,
              from: AppTab.home,
              target: AppTab.growth,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppActionCard(
            icon: AppIcons.reminder,
            title: 'Atur pengingat timbang',
            subtitle: 'Kelola notifikasi harian dan status jadwal.',
            onTap: () => AppNavigator.goToTab(
              context,
              from: AppTab.home,
              target: AppTab.reminder,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppSurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ringkasan cepat',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Aplikasi fokus pada catat berat badan, grafik kenaikan, pengingat harian, dan alert yang penting saja.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
