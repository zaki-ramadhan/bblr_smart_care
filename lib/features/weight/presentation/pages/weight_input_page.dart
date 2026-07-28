import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../application/app_scope.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/navigation/app_tab.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_loading_state.dart';
import '../../../../core/widgets/app_shell_scaffold.dart';
import '../../../../core/widgets/app_surface_card.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../features/shared/presentation/widgets/baby_profile_card.dart';
import '../widgets/edit_weight_bottom_sheet.dart';
import '../widgets/weight_entry_form.dart';

class WeightInputPage extends StatelessWidget {
  const WeightInputPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.watch(context);
    final baby = controller.baby;

    return AppShellScaffold(
      currentTab: AppTab.weight,
      title: 'Input Berat Badan',
      subtitle:
          'Gunakan form yang konsisten agar riwayat timbang mingguan tetap rapi dan valid.',
      body: Column(
        children: [
          if (baby != null && baby.hasIdentity) ...[
            BabyProfileCard(baby: baby),
            const SizedBox(height: AppSpacing.md),
          ],
          if (controller.isLoading && !controller.hasLoaded)
            const AppLoadingState()
          else if (baby == null || !baby.hasIdentity)
            AppEmptyState(
              title: 'Data bayi belum tersedia',
              description:
                  'Profil bayi belum ada, jadi form timbang belum bisa digunakan.',
              actionLabel: 'Lihat Profil',
              onAction: () => controller.setTab(AppTab.profile),
            )
          else if (controller.hasLoadError && controller.entries.isEmpty)
            AppEmptyState(
              title: 'Riwayat timbang belum siap',
              description:
                  controller.loadErrorMessage ?? 'Data timbang gagal dimuat.',
              actionLabel: 'Coba lagi',
              onAction: controller.retryLoad,
            )
          else ...[
            const WeightEntryForm(showTitle: false),
            const SizedBox(height: AppSpacing.md),
            if (controller.entries.isEmpty)
              const AppEmptyState(
                title: 'Belum ada data timbang',
                description:
                    'Tambahkan catatan pertama untuk mulai memantau pertumbuhan.',
              )
            else ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Riwayat terbaru',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      AppRouter.buildWeightHistoryRoute(),
                    ),
                    style: TextButton.styleFrom(
                      textStyle: const TextStyle(fontSize: 16),
                    ),
                    child: const Text('Lihat semua'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              ...controller.entries.reversed.take(5).map((entry) {
                final formattedDate = DateFormat(
                  'dd MMM yyyy, HH:mm',
                ).format(entry.measuredAt);
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: GestureDetector(
                    onTap: () => EditWeightBottomSheet.show(context, entry),
                    child: AppSurfaceCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${entry.weightGram} gram',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                              ),
                              const Icon(
                                Icons.edit_outlined,
                                size: 18,
                                color: AppColors.primary600,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            formattedDate,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          if (entry.note.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              entry.note,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ],
        ],
      ),
    );
  }
}
