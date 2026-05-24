import 'package:flutter/material.dart';

import '../../../../application/app_scope.dart';
import '../../../../core/navigation/app_tab.dart';
import '../../../alerts/presentation/pages/alerts_page.dart';
import '../../../growth/presentation/pages/growth_chart_page.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../reminders/presentation/pages/reminder_page.dart';
import '../../../weight/presentation/pages/weight_input_page.dart';

class RootTabPage extends StatelessWidget {
  const RootTabPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.watch(context);
    final currentTab = controller.currentTab;

    return Scaffold(
      body: _buildPage(currentTab),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentTab.index,
        onDestinationSelected: (index) =>
            controller.setTab(AppTab.values[index]),
        destinations: AppTab.values
            .map(
              (tab) => NavigationDestination(
                icon: Icon(tab.inactiveIcon),
                selectedIcon: Icon(tab.activeIcon),
                label: tab.label,
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildPage(AppTab tab) {
    return KeyedSubtree(
      key: ValueKey(tab),
      child: switch (tab) {
        AppTab.home => const HomePage(),
        AppTab.weight => const WeightInputPage(),
        AppTab.growth => const GrowthChartPage(),
        AppTab.reminder => const ReminderPage(),
        AppTab.profile => const ProfilePage(),
      },
    );
  }
}
