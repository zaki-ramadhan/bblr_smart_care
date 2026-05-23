import 'package:flutter/material.dart';

class ReminderSetting {
  const ReminderSetting({
    required this.hour,
    required this.minute,
    required this.timezone,
    required this.enabled,
  });

  final int hour;
  final int minute;
  final String timezone;
  final bool enabled;

  TimeOfDay get timeOfDay => TimeOfDay(hour: hour, minute: minute);

  ReminderSetting copyWith({
    int? hour,
    int? minute,
    String? timezone,
    bool? enabled,
  }) {
    return ReminderSetting(
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      timezone: timezone ?? this.timezone,
      enabled: enabled ?? this.enabled,
    );
  }
}
