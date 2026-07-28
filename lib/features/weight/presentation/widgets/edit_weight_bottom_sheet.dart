import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:day_night_time_picker/day_night_time_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../application/app_scope.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../data/models/weight_entry.dart';
import 'weight_form_widgets.dart';

class EditWeightBottomSheet extends StatefulWidget {
  const EditWeightBottomSheet({
    super.key,
    required this.entry,
  });

  final WeightEntry entry;

  static Future<void> show(BuildContext context, WeightEntry entry) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EditWeightBottomSheet(entry: entry),
    );
  }

  @override
  State<EditWeightBottomSheet> createState() => _EditWeightBottomSheetState();
}

class _EditWeightBottomSheetState extends State<EditWeightBottomSheet> {
  late final TextEditingController _weightController;
  late final TextEditingController _noteController;

  late DateTime _selectedDate;
  late Time _selectedTime;
  bool _saving = false;
  bool _deleting = false;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _weightController = TextEditingController(
      text: widget.entry.weightGram.toString(),
    );
    _noteController = TextEditingController(text: widget.entry.note);
    _selectedDate = widget.entry.measuredAt;
    _selectedTime = Time(
      hour: widget.entry.measuredAt.hour,
      minute: widget.entry.measuredAt.minute,
    );
  }

  @override
  void dispose() {
    _weightController.dispose();
    _noteController.dispose();
    super.dispose();
  }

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
              firstDate: DateTime(2020, 1, 1),
              lastDate: DateTime(2035, 12, 31),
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
            onPressed: () =>
                Navigator.of(context).pop(<DateTime>[selectedDate]),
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
        okStyle: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
        ),
        cancelStyle: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Future<void> _save() async {
    setState(() => _submitted = true);
    if (_weightError != null) return;

    setState(() => _saving = true);

    final measuredAt = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final result = await AppScope.read(context).updateWeightEntry(
      id: widget.entry.id,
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

    Navigator.of(context).pop();
    await AppFeedback.showSuccess(context, 'Data timbang berhasil diperbarui.');
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Catatan Timbang?'),
        content: const Text(
          'Data timbang ini akan dihapus permanen dan tidak dapat dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() => _deleting = true);

    final result =
        await AppScope.read(context).deleteWeightEntry(widget.entry.id);

    if (!mounted) return;
    setState(() => _deleting = false);

    if (!result.isSuccess) {
      await AppFeedback.showError(context, result.message);
      return;
    }

    Navigator.of(context).pop();
    await AppFeedback.showSuccess(context, 'Data timbang telah dihapus.');
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.watch(context);
    final sortedEntries = [...controller.entries]
      ..sort((a, b) => a.measuredAt.compareTo(b.measuredAt));
    final isInitialEntry = sortedEntries.isNotEmpty &&
        sortedEntries.first.id == widget.entry.id;

    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final formattedDate =
        MaterialLocalizations.of(context).formatMediumDate(_selectedDate);
    final formattedTime = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: _selectedTime.hour, minute: _selectedTime.minute),
      alwaysUse24HourFormat: true,
    );

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.lg + bottomInset,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Edit Data Timbang',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      if (isInitialEntry) ...[
                        const SizedBox(height: 2),
                        Text(
                          'Catatan Penimbangan Awal',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.primary600,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // Date
            FieldLabel(label: 'Tanggal penimbangan', required: true),
            const SizedBox(height: AppSpacing.sm),
            PickerTrigger(
              icon: AppIcons.calendar,
              label: formattedDate,
              onTap: _pickDate,
            ),
            const SizedBox(height: AppSpacing.md),

            // Weight
            FieldLabel(label: 'Berat badan', required: true),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _weightController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(5),
              ],
              onChanged: (_) {
                if (_submitted) setState(() {});
              },
              decoration: InputDecoration(
                hintText: 'Contoh: 2100',
                suffixText: 'gram',
                errorText: _weightError,
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Time
            FieldLabel(label: 'Jam penimbangan', required: true),
            const SizedBox(height: AppSpacing.sm),
            PickerTrigger(
              icon: AppIcons.clock,
              label: formattedTime,
              onTap: _pickTime,
            ),
            const SizedBox(height: AppSpacing.md),

            // Note
            const FieldLabel(label: 'Catatan singkat'),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _noteController,
              maxLines: 2,
              maxLength: 140,
              decoration: InputDecoration(
                hintText: 'Catatan tambahan...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Actions
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (_saving || _deleting) ? null : _save,
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text('Simpan Perubahan'),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (!isInitialEntry)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.danger),
                  ),
                  onPressed: (_saving || _deleting) ? null : _delete,
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: _deleting
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(AppColors.danger),
                          ),
                        )
                      : const Text('Hapus Catatan Timbang'),
                ),
              )
            else
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    'ℹ️ Data penimbangan awal tidak dapat dihapus, hanya dapat diedit.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
