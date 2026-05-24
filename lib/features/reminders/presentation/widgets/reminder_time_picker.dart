import 'package:day_night_time_picker/day_night_time_picker.dart';
import 'package:flutter/material.dart';

abstract final class ReminderTimePicker {
  static Future<TimeOfDay?> pick(
    BuildContext context,
    TimeOfDay initialTime,
  ) async {
    var selected = Time(hour: initialTime.hour, minute: initialTime.minute);

    await Navigator.of(context).push(
      showPicker(
        context: context,
        value: selected,
        onChange: (value) => selected = value,
        is24HrFormat: true,
        okStyle: const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600),
        cancelStyle: const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600),
      ),
    );

    return TimeOfDay(hour: selected.hour, minute: selected.minute);
  }
}
