import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:day_night_time_picker/day_night_time_picker.dart';
import 'package:flutter/material.dart';

import '../../../../application/app_scope.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/app_surface_card.dart';
import '../../../../core/widgets/modals/app_modal_sheet.dart';

class WeightEntryFormSheet extends StatefulWidget {
  const WeightEntryFormSheet({super.key});

  static Future<void> show(BuildContext context) {
    return AppModalSheet.show<void>(
      context,
      child: const Padding(
        padding: EdgeInsets.fromLTRB(18, 12, 18, 18),
        child: WeightEntryFormSheet(),
      ),
    );
  }

  @override
  State<WeightEntryFormSheet> createState() => _WeightEntryFormSheetState();
}

class _WeightEntryFormSheetState extends State<WeightEntryFormSheet> {
  final _weightController = TextEditingController();
  final _noteController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  Time _selectedTime = Time(hour: 8, minute: 0);
  bool _saving = false;

  @override
  void dispose() {
    _weightController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final formattedTime = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: _selectedTime.hour, minute: _selectedTime.minute),
      alwaysUse24HourFormat: true,
    );

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tambah data timbang',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.md),
          CalendarDatePicker2(
            config: CalendarDatePicker2Config(
              calendarType: CalendarDatePicker2Type.single,
              selectedDayHighlightColor: Theme.of(context).colorScheme.primary,
            ),
            value: [_selectedDate],
            onValueChanged: (dates) {
              if (dates.isEmpty) {
                return;
              }
              setState(() => _selectedDate = dates.first);
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          AppSurfaceCard(
            child: Column(
              children: [
                TextField(
                  controller: _weightController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Berat badan (gram)',
                    prefixIcon: Icon(AppIcons.weightOutline),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _noteController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Catatan opsional',
                    prefixIcon: Icon(AppIcons.info),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(AppIcons.clock),
                  title: const Text('Jam penimbangan'),
                  subtitle: Text(formattedTime),
                  onTap: _pickTime,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ElevatedButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? 'Menyimpan...' : 'Simpan Data'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickTime() async {
    await Navigator.of(context).push(
      showPicker(
        context: context,
        value: _selectedTime,
        onChange: (time) => _selectedTime = time,
        minuteInterval: TimePickerInterval.ONE,
        is24HrFormat: true,
      ),
    );
    setState(() {});
  }

  Future<void> _save() async {
    final weightGram = int.tryParse(_weightController.text.trim());
    if (weightGram == null || weightGram <= 0) {
      await AppFeedback.showError(
        context,
        'Berat badan harus berupa angka di atas 0.',
      );
      return;
    }

    setState(() => _saving = true);
    final controller = AppScope.read(context);
    final measuredAt = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final result = await controller.addWeightEntry(
      weightGram: weightGram,
      measuredAt: measuredAt,
      note: _noteController.text,
    );

    if (mounted) {
      setState(() => _saving = false);
    }

    if (!mounted) {
      return;
    }

    if (!result.isSuccess) {
      await AppFeedback.showError(context, result.message);
      return;
    }

    Navigator.of(context).pop();
    await AppFeedback.showSuccess(context, result.message);
  }
}
