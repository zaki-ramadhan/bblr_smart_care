import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:day_night_time_picker/day_night_time_picker.dart';
import 'package:flutter/material.dart';

import '../../../../application/app_scope.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/app_surface_card.dart';

class WeightEntryForm extends StatefulWidget {
  const WeightEntryForm({
    super.key,
    this.onSaved,
    this.showTitle = true,
    this.submitLabel = 'Simpan',
  });

  final Future<void> Function()? onSaved;
  final bool showTitle;
  final String submitLabel;

  @override
  State<WeightEntryForm> createState() => _WeightEntryFormState();
}

class _WeightEntryFormState extends State<WeightEntryForm> {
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
    final formattedDate = MaterialLocalizations.of(
      context,
    ).formatMediumDate(_selectedDate);
    final formattedTime = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: _selectedTime.hour, minute: _selectedTime.minute),
      alwaysUse24HourFormat: true,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showTitle) ...[
          Text(
            'Tambah data timbang',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        AppSurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tanggal penimbangan',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              _PickerTrigger(
                icon: AppIcons.calendar,
                label: formattedDate,
                onTap: _pickDate,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Berat badan (gram)',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _weightController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  hintText: 'Contoh: 2190',
                  suffixText: 'gram',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Jam penimbangan',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              _PickerTrigger(
                icon: AppIcons.clock,
                label: formattedTime,
                onTap: _pickTime,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Catatan singkat',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              Builder(
                builder: (context) {
                  final scheme = Theme.of(context).colorScheme;
                  return TextField(
                    controller: _noteController,
                    maxLines: 2,
                    maxLength: 140,
                    decoration: InputDecoration(
                      hintText:
                          'Timbang bayi pada jam yang sama setiap hari sebelum menyusu.',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: scheme.outline),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: scheme.primary,
                          width: 1.2,
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? 'Menyimpan...' : widget.submitLabel),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _pickDate() async {
    var selectedDate = _selectedDate;
    final dates = await showDialog<List<DateTime>>(
      context: context,
      builder: (context) {
        return AlertDialog(
          contentPadding: const EdgeInsets.fromLTRB(10, 16, 10, 10),
          content: SizedBox(
            width: 340,
            child: CalendarDatePicker2(
              config: CalendarDatePicker2Config(
                calendarType: CalendarDatePicker2Type.single,
                selectedDayHighlightColor: Theme.of(
                  context,
                ).colorScheme.primary,
                firstDate: DateTime(2025, 1, 1),
                lastDate: DateTime.now(),
              ),
              value: [selectedDate],
              onValueChanged: (dates) {
                if (dates.isEmpty) {
                  return;
                }
                selectedDate = dates.first;
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(context).pop(<DateTime>[selectedDate]),
              child: const Text('Pilih'),
            ),
          ],
        );
      },
    );

    if (dates == null || dates.isEmpty) {
      return;
    }

    setState(() => _selectedDate = dates.first);
  }

  Future<void> _pickTime() async {
    var cancelled = false;
    await Navigator.of(context).push(
      showPicker(
        context: context,
        value: _selectedTime,
        onChange: (time) => _selectedTime = time,
        onCancel: () {
          cancelled = true;
          Navigator.of(context).pop();
        },
        minuteInterval: TimePickerInterval.ONE,
        is24HrFormat: true,
        okStyle: const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600),
        cancelStyle: const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600),
      ),
    );
    if (!cancelled) setState(() {});
  }

  Future<void> _save() async {
    final validationMessage = _validate();
    if (validationMessage != null) {
      await AppFeedback.showError(context, validationMessage);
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
      weightGram: int.parse(_weightController.text.trim()),
      measuredAt: measuredAt,
      note: _noteController.text.trim(),
    );

    if (!mounted) {
      return;
    }

    setState(() => _saving = false);

    if (!result.isSuccess) {
      await AppFeedback.showError(context, result.message);
      return;
    }

    _weightController.clear();
    _noteController.clear();
    _selectedDate = DateTime.now();
    _selectedTime = Time(hour: 8, minute: 0);
    await widget.onSaved?.call();
    if (!mounted) {
      return;
    }
    setState(() {});
    await AppFeedback.showSuccess(context, result.message);
  }

  String? _validate() {
    final weightGram = int.tryParse(_weightController.text.trim());
    if (weightGram == null || weightGram <= 0) {
      return 'Berat badan harus berupa angka di atas 0.';
    }
    if (weightGram < 500 || weightGram > 7000) {
      return 'Masukkan berat badan yang masuk akal untuk bayi dalam gram.';
    }

    final measuredAt = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );
    if (measuredAt.isAfter(DateTime.now())) {
      return 'Tanggal dan jam timbang tidak boleh melebihi waktu saat ini.';
    }

    return null;
  }
}

class _PickerTrigger extends StatelessWidget {
  const _PickerTrigger({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Theme.of(context).colorScheme.outline),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(label)),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}
