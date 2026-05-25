import 'package:flutter/material.dart';

import '../../../../application/app_controller.dart';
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
import '../widgets/reminder_time_picker.dart';

class ReminderPage extends StatelessWidget {
  const ReminderPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.watch(context);

    return AppShellScaffold(
      currentTab: AppTab.reminder,
      title: 'Pengingat',
      subtitle:
          'Siapkan pengingat yang jelas untuk menjaga disiplin timbang mingguan.',
      body: _buildBody(context, controller: controller),
    );
  }

  Widget _buildBody(BuildContext context, {required AppController controller}) {
    final reminder = controller.reminder;

    if (controller.isLoading && !controller.hasLoaded) {
      return const AppLoadingState();
    }

    if (controller.hasLoadError &&
        (reminder == null || !reminder.isConfigured)) {
      return AppEmptyState(
        title: 'Data gagal dimuat',
        description: 'Terjadi masalah saat memuat pengingat. Periksa koneksi internet Anda lalu coba lagi.',
        actionLabel: 'Muat Ulang',
        onAction: controller.retryLoad,
      );
    }

    if (reminder == null || !reminder.isConfigured) {
      return AppEmptyState(
        title: 'Pengingat belum diatur',
        description: 'Aktifkan pengingat mingguan agar Anda tidak lupa menimbang bayi setiap minggu.',
        actionLabel: 'Aktifkan Pengingat',
        onAction: () async {
          final result = await controller.initializeReminder();
          if (context.mounted && !result.isSuccess) {
            await AppFeedback.showError(context, result.message);
          }
        },
      );
    }

    final formattedTime = MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(reminder.timeOfDay, alwaysUse24HourFormat: true);

    return Column(
      children: [
        AppSurfaceCard(
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.md),
              Image.asset('assets/img/clock.png', width: 148, height: 148),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Waktu Penimbangan',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                formattedTime,
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  color: AppColors.primary700,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Jangan lupa menimbang berat badan bayi minggu ini.',
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: () async {
                      final selectedTime = await ReminderTimePicker.pick(
                        context,
                        reminder.timeOfDay,
                      );
                      if (selectedTime == null || !context.mounted) return;
                      final result = await controller.updateReminderTime(selectedTime);
                      if (!context.mounted) return;
                      if (!result.isSuccess) {
                        await AppFeedback.showError(context, result.message);
                        return;
                      }
                      await AppFeedback.showSuccess(context, result.message);
                    },
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 42),
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                    ),
                    child: const Text('Ubah Jadwal'),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle_rounded,
                          color: AppColors.success, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        'Aktif',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.success,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppSurfaceCard(
          child: Row(
            children: [
              const Icon(AppIcons.info, color: AppColors.primary700, size: 18),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Timezone aktif: ${reminder.timezone}. Notifikasi luar aplikasi dijadwalkan mengikuti jam ini.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
