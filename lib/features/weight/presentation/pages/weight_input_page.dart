import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../application/app_scope.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/navigation/app_tab.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_shell_scaffold.dart';
import '../../../../core/widgets/app_surface_card.dart';
import '../widgets/weight_entry_form_sheet.dart';

class WeightInputPage extends StatelessWidget {
  const WeightInputPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.watch(context);

    return AppShellScaffold(
      currentTab: AppTab.weight,
      title: 'Input Berat Badan',
      subtitle:
          'Gunakan form yang konsisten agar riwayat timbang tetap rapi dan valid.',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => WeightEntryFormSheet.show(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah'),
      ),
      body: Column(
        children: [
          AppSurfaceCard(
            child: Row(
              children: [
                const Icon(AppIcons.info, size: 18),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Field inti: tanggal, jam, berat badan, dan catatan singkat. Validasi menolak berat 0 gram.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (controller.entries.isEmpty)
            const AppEmptyState(
              title: 'Belum ada data timbang',
              description:
                  'Tambahkan catatan pertama untuk mulai memantau pertumbuhan.',
            )
          else
            ...controller.entries.reversed.map((entry) {
              final formattedDate = DateFormat(
                'dd MMM yyyy, HH:mm',
              ).format(entry.measuredAt);
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AppSurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '${entry.weightGram} gram',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const Spacer(),
                          Text(
                            formattedDate,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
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
              );
            }),
        ],
      ),
    );
  }
}
