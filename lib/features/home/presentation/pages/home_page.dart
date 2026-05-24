import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../application/app_controller.dart';
import '../../../../application/app_scope.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/navigation/app_tab.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_loading_state.dart';
import '../../../../core/widgets/app_metric_card.dart';
import '../../../../core/widgets/app_shell_scaffold.dart';
import '../../../../data/models/baby_profile.dart';
import '../../../../data/models/weight_entry.dart';
import '../../../shared/presentation/widgets/baby_profile_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.watch(context);
    final baby = controller.baby;
    final latestEntry = controller.latestEntry;

    return AppShellScaffold(
      currentTab: AppTab.home,
      title: 'Beranda',
      subtitle:
          'Monitoring harian berat badan bayi BBLR dengan alur yang sederhana.',
      body: _buildBody(
        context,
        controller: controller,
        baby: baby,
        latestEntry: latestEntry,
      ),
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required AppController controller,
    required BabyProfile? baby,
    required WeightEntry? latestEntry,
  }) {
    if (controller.isLoading && !controller.hasLoaded) {
      return const AppLoadingState();
    }

    if (controller.hasLoadError && (baby == null || !baby.hasIdentity)) {
      return AppEmptyState(
        title: 'Beranda belum siap',
        description:
            controller.loadErrorMessage ?? 'Data aplikasi gagal dimuat.',
        actionLabel: 'Coba lagi',
        onAction: controller.retryLoad,
      );
    }

    if (baby == null || !baby.hasIdentity || latestEntry == null) {
      return AppEmptyState(
        title: 'Data utama belum lengkap',
        description:
            'Data bayi dan catatan timbang pertama belum tersedia. Gunakan fitur seeder di profil untuk mengisi data.',
        actionLabel: 'Buka Profil',
        onAction: () => controller.setTab(AppTab.profile),
      );
    }

    final latestDate = DateFormat('dd MMM yyyy').format(latestEntry.measuredAt);
    final gainLabel = controller.latestGainGram >= 0
        ? '+${controller.latestGainGram} gram'
        : '${controller.latestGainGram} gram';

    return Column(
      children: [
        BabyProfileCard(baby: baby),
        const SizedBox(height: AppSpacing.md),
        AppMetricCard(
          label: 'Berat badan terakhir',
          value: '${latestEntry.weightGram} gram',
          caption: latestDate,
        ),
        const SizedBox(height: AppSpacing.md),
        AppMetricCard(
          label: 'Kenaikan dari kemarin',
          value: gainLabel,
          caption: latestEntry.note.isEmpty
              ? 'Pantau penimbangan di jam yang sama setiap hari.'
              : latestEntry.note,
          valueColor: AppColors.success,
        ),
        const SizedBox(height: AppSpacing.md),
        AppMetricCard(
          label: 'Target berat badan',
          value: '${baby.targetMinGainGram}-${baby.targetMaxGainGram} gram/hari',
          caption: 'Pastikan kenaikan harian tetap stabil.',
          valueColor: AppColors.secondary700,
        ),
      ],
    );
  }
}
