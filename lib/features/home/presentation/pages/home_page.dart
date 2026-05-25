import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../application/app_controller.dart';
import '../../../../application/app_scope.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/navigation/app_tab.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_loading_state.dart';
import '../../../../core/widgets/app_shell_scaffold.dart';
import '../../../../data/models/baby_profile.dart';
import '../../../../data/models/weight_entry.dart';
import '../../../shared/presentation/widgets/baby_profile_card.dart';
import '../widgets/education_banner.dart';
import '../widgets/gain_card.dart';
import '../widgets/target_card.dart';
import '../widgets/weight_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.watch(context);
    return AppShellScaffold(
      currentTab: AppTab.home,
      title: 'Beranda',
      subtitle: 'Monitoring mingguan berat badan bayi BBLR dengan alur yang sederhana.',
      body: _buildBody(context, controller: controller),
    );
  }

  Widget _buildBody(BuildContext context, {required AppController controller}) {
    final baby = controller.baby;
    final latestEntry = controller.latestEntry;

    if (controller.isLoading && !controller.hasLoaded) {
      return const AppLoadingState();
    }

    if (controller.hasLoadError && (baby == null || !baby.hasIdentity)) {
      return AppEmptyState(
        title: 'Data gagal dimuat',
        description: 'Terjadi masalah saat memuat data. Periksa koneksi internet Anda lalu coba lagi.',
        actionLabel: 'Muat Ulang',
        onAction: controller.retryLoad,
      );
    }

    if (baby == null || !baby.hasIdentity) {
      return AppEmptyState(
        title: 'Data bayi belum ada',
        description: 'Tambahkan data bayi terlebih dahulu agar beranda dapat menampilkan informasi pemantauan.',
        actionLabel: 'Lengkapi Data Bayi',
        onAction: () => controller.setTab(AppTab.profile),
      );
    }

    if (latestEntry == null) {
      return AppEmptyState(
        title: 'Belum ada catatan timbang',
        description: 'Catat berat badan ${baby.name} minggu ini untuk mulai memantau perkembangannya.',
        actionLabel: 'Catat Timbang Pertama',
        onAction: () => controller.setTab(AppTab.weight),
      );
    }

    return _HomeContent(
      controller: controller,
      baby: baby,
      latestEntry: latestEntry,
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({
    required this.controller,
    required this.baby,
    required this.latestEntry,
  });

  final AppController controller;
  final BabyProfile baby;
  final WeightEntry latestEntry;

  @override
  Widget build(BuildContext context) {
    final latestDate = DateFormat('dd MMM yyyy').format(latestEntry.measuredAt);
    final gainGram = controller.previousEntry != null ? controller.latestGainGram : null;

    return Column(
      children: [
        BabyProfileCard(baby: baby),
        const SizedBox(height: AppSpacing.md),
        WeightCard(weightGram: latestEntry.weightGram, date: latestDate),
        const SizedBox(height: AppSpacing.md),
        GainCard(
          gainGram: gainGram,
          note: latestEntry.note,
          previousWeightGram: controller.previousEntry?.weightGram,
          currentWeightGram: latestEntry.weightGram,
          averageGain: controller.averageWeeklyGainGram,
          weekCount: controller.entries.length - 1,
        ),
        const SizedBox(height: AppSpacing.md),
        TargetCard(
          baby: baby,
          gainGram: gainGram,
          onCatatTimbang: () => controller.setTab(AppTab.weight),
        ),
        const SizedBox(height: AppSpacing.md),
        const EducationBanner(),
      ],
    );
  }
}
