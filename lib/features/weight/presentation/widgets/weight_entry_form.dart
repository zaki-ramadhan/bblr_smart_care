import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:day_night_time_picker/day_night_time_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../application/app_scope.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/app_surface_card.dart';
import 'weight_form_widgets.dart';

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
  bool _submitted = false;

  String? get _weightError {
    if (!_submitted) return null;
    final text = _weightController.text.trim();
    if (text.isEmpty) return 'Berat badan wajib diisi.';
    final val = int.tryParse(text);
    if (val == null || val <= 0) return 'Berat badan tidak valid.';
    if (val < 100) return 'Berat badan terlalu kecil.';
    if (val > 10000) return 'Berat badan terlalu besar.';
    return null;
  }

  String? get _timeError {
    if (!_submitted) return null;
    final measuredAt = DateTime(
      _selectedDate.year, _selectedDate.month, _selectedDate.day,
      _selectedTime.hour, _selectedTime.minute,
    );
    if (measuredAt.isAfter(DateTime.now())) {
      return 'Jam timbang tidak boleh melebihi waktu saat ini.';
    }
    return null;
  }

  @override
  void dispose() {
    _weightController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate =
        MaterialLocalizations.of(context).formatMediumDate(_selectedDate);
    final formattedTime = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: _selectedTime.hour, minute: _selectedTime.minute),
      alwaysUse24HourFormat: true,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showTitle) ...[
          Text('Tambah data timbang', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
        ],
        AppSurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FieldLabel(label: 'Tanggal penimbangan', required: true),
              const SizedBox(height: AppSpacing.sm),
              PickerTrigger(
                icon: AppIcons.calendar,
                label: formattedDate,
                onTap: _pickDate,
              ),
              const SizedBox(height: AppSpacing.md),
              FieldLabel(label: 'Berat badan', required: true),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _weightController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(5),
                ],
                onChanged: (_) { if (_submitted) setState(() {}); },
                decoration: InputDecoration(
                  hintText: 'Contoh: 2100',
                  suffixText: 'gram',
                  errorText: _weightError,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              FieldLabel(label: 'Jam penimbangan', required: true),
              const SizedBox(height: AppSpacing.sm),
              PickerTrigger(
                icon: AppIcons.clock,
                label: formattedTime,
                onTap: _pickTime,
                errorText: _timeError,
              ),
              const SizedBox(height: AppSpacing.md),
              const FieldLabel(label: 'Catatan singkat'),
              const SizedBox(height: AppSpacing.sm),
              Builder(
                builder: (context) {
                  final scheme = Theme.of(context).colorScheme;
                  return TextField(
                    controller: _noteController,
                    maxLines: 2,
                    maxLength: 140,
                    decoration: InputDecoration(
                      hintText: 'Timbang bayi pada jam yang sama setiap minggu sebelum menyusu.',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: scheme.outline),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: scheme.primary, width: 1.2),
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
                  child: _saving
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
                      : Text(widget.submitLabel),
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
      builder: (context) => AlertDialog(
        contentPadding: const EdgeInsets.fromLTRB(10, 16, 10, 10),
        content: SizedBox(
          width: 340,
          child: CalendarDatePicker2(
            config: CalendarDatePicker2Config(
              calendarType: CalendarDatePicker2Type.single,
              selectedDayHighlightColor: Theme.of(context).colorScheme.primary,
              firstDate: DateTime(2025, 1, 1),
              lastDate: DateTime.now(),
            ),
            value: [selectedDate],
            onValueChanged: (dates) {
              if (dates.isEmpty) return;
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
            onPressed: () => Navigator.of(context).pop(<DateTime>[selectedDate]),
            child: const Text('Pilih'),
          ),
        ],
      ),
    );

    if (dates == null || dates.isEmpty) return;
    setState(() => _selectedDate = dates.first);
  }

  Future<void> _pickTime() async {
    await Navigator.of(context).push(
      showPicker(
        context: context,
        value: _selectedTime,
        onChange: (_) {},
        onChangeDateTime: (dt) =>
            setState(() => _selectedTime = Time(hour: dt.hour, minute: dt.minute)),
        onCancel: () => Navigator.of(context).pop(),
        minuteInterval: TimePickerInterval.ONE,
        is24HrFormat: true,
        okStyle: const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600),
        cancelStyle: const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600),
      ),
    );
  }

  Future<void> _save() async {
    setState(() => _submitted = true);
    if (_weightError != null || _timeError != null) return;

    setState(() => _saving = true);

    final measuredAt = DateTime(
      _selectedDate.year, _selectedDate.month, _selectedDate.day,
      _selectedTime.hour, _selectedTime.minute,
    );

    final result = await AppScope.read(context).addWeightEntry(
      weightGram: int.parse(_weightController.text.trim()),
      measuredAt: measuredAt,
      note: _noteController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _saving = false);

    if (!result.isSuccess) {
      await AppFeedback.showError(context, result.message);
      return;
    }

    _weightController.clear();
    _noteController.clear();
    _selectedDate = DateTime.now();
    _selectedTime = Time(hour: 8, minute: 0);
    _submitted = false;
    await widget.onSaved?.call();
    if (!mounted) return;
    setState(() {});
    await AppFeedback.showSuccess(context, result.message);
  }
}
