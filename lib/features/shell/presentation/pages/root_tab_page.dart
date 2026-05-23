import 'package:flutter/material.dart';

import '../../../../core/navigation/app_tab.dart';
import '../../../alerts/presentation/pages/alerts_page.dart';
import '../../../growth/presentation/pages/growth_chart_page.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../../../reminders/presentation/pages/reminder_page.dart';
import '../../../weight/presentation/pages/weight_input_page.dart';

class RootTabPage extends StatelessWidget {
  const RootTabPage({super.key, required this.currentTab});

  final AppTab currentTab;

  @override
  Widget build(BuildContext context) {
    return switch (currentTab) {
      AppTab.home => const HomePage(),
      AppTab.weight => const WeightInputPage(),
      AppTab.growth => const GrowthChartPage(),
      AppTab.reminder => const ReminderPage(),
      AppTab.alert => const AlertsPage(),
    };
  }
}
