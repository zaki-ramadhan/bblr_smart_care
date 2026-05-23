import 'package:flutter/material.dart';

import '../constants/app_icons.dart';

enum AppTab {
  home(
    label: 'Beranda',
    activeIcon: AppIcons.home,
    inactiveIcon: AppIcons.homeOutline,
  ),
  weight(
    label: 'Input BB',
    activeIcon: AppIcons.weight,
    inactiveIcon: AppIcons.weightOutline,
  ),
  growth(
    label: 'Grafik',
    activeIcon: AppIcons.chart,
    inactiveIcon: AppIcons.chartOutline,
  ),
  reminder(
    label: 'Pengingat',
    activeIcon: AppIcons.reminder,
    inactiveIcon: AppIcons.reminderOutline,
  ),
  alert(
    label: 'Alert',
    activeIcon: AppIcons.alert,
    inactiveIcon: AppIcons.alertOutline,
  );

  const AppTab({
    required this.label,
    required this.activeIcon,
    required this.inactiveIcon,
  });

  final String label;
  final IconData activeIcon;
  final IconData inactiveIcon;
}
