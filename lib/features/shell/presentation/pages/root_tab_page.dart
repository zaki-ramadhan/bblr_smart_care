import 'package:flutter/material.dart';

import '../../../../application/app_scope.dart';
import '../../../../core/navigation/app_tab.dart';
import '../../../growth/presentation/pages/growth_chart_page.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../profile/presentation/widgets/edit_baby_sheet.dart';
import '../../../reminders/presentation/pages/reminder_page.dart';
import '../../../weight/presentation/pages/weight_input_page.dart';

class RootTabPage extends StatefulWidget {
  const RootTabPage({super.key});

  @override
  State<RootTabPage> createState() => _RootTabPageState();
}

class _RootTabPageState extends State<RootTabPage> {
  static const _pages = <Widget>[
    HomePage(),
    WeightInputPage(),
    GrowthChartPage(),
    ReminderPage(),
    ProfilePage(),
  ];
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowBabySetup());
  }

  void _maybeShowBabySetup() {
    final controller = AppScope.read(context);
    if (!controller.needsBabySetup) return;
    controller.clearNeedsBabySetup();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const EditBabySheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.watch(context);
    final currentTab = controller.currentTab;

    return Scaffold(
      body: IndexedStack(
        index: currentTab.index,
        children: _pages,
      ),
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
}
