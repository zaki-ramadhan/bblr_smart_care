import 'package:flutter/material.dart';

import '../../../../application/app_scope.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/navigation/app_tab.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/app_shell_scaffold.dart';
import '../../../../core/widgets/app_surface_card.dart';
import '../../../../core/widgets/modals/app_confirm_dialog.dart';
import '../widgets/reminder_time_picker.dart';

class ReminderPage extends StatelessWidget {
  const ReminderPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.watch(context);
    final reminder = controller.reminder;

    if (reminder == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final formattedTime = MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(reminder.timeOfDay, alwaysUse24HourFormat: true);

    return AppShellScaffold(
      currentTab: AppTab.reminder,
      title: 'Pengingat',
      subtitle:
          'Siapkan pengingat yang jelas untuk menjaga disiplin timbang harian.',
      body: Column(
        children: [
          AppSurfaceCard(
            child: Column(
              children: [
                Text(
                  'Jadwal utama',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  formattedTime,
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Timezone: ${reminder.timezone}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          final selectedTime = await ReminderTimePicker.pick(
                            context,
                            reminder.timeOfDay,
                          );
                          if (selectedTime == null || !context.mounted) {
                            return;
                          }
                          final result = await controller.updateReminderTime(
                            selectedTime,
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
                        child: const Text('Ubah Jadwal'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: SwitchListTile(
                        value: reminder.enabled,
                        onChanged: (value) async {
                          if (!value) {
                            final confirmed = await AppConfirmDialog.show(
                              context,
                              title: 'Matikan pengingat?',
                              message:
                                  'Pengingat harian tidak akan muncul sampai diaktifkan lagi.',
                              confirmLabel: 'Matikan',
                            );
                            if (!confirmed || !context.mounted) {
                              return;
                            }
                          }
                          final result = await controller.toggleReminder(value);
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
                        title: const Text('Aktif'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppSurfaceCard(
            child: Text(
              'Notifikasi luar aplikasi disiapkan lewat local notification service. Push notification Firebase bisa dihubungkan setelah kredensial final tersedia.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
