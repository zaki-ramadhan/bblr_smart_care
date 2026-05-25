import 'package:day_night_time_picker/day_night_time_picker.dart';
import 'package:flutter/material.dart';

abstract final class ReminderTimePicker {
  static Future<TimeOfDay?> pick(
    BuildContext context,
    TimeOfDay initialTime,
  ) async {
    TimeOfDay? result;

    await Navigator.of(context).push(
      showPicker(
        context: context,
        value: Time(hour: initialTime.hour, minute: initialTime.minute),
        onChange: (_) {},
        onChangeDateTime: (dt) =>
            result = TimeOfDay(hour: dt.hour, minute: dt.minute),
        onCancel: () => Navigator.of(context).pop(),
        is24HrFormat: true,
        okStyle: const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600),
        cancelStyle: const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600),
      ),
    );

    return result;
  }
}
