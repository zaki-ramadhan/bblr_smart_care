import 'package:flutter/material.dart';

import '../../application/app_scope.dart';
import '../constants/app_spacing.dart';
import '../navigation/app_navigator.dart';
import '../navigation/app_tab.dart';
import '../theme/app_colors.dart';

class AppShellScaffold extends StatelessWidget {
  const AppShellScaffold({
    super.key,
    required this.currentTab,
    required this.title,
    required this.subtitle,
    required this.body,
    this.floatingActionButton,
  });

  final AppTab currentTab;
  final String title;
  final String subtitle;
  final Widget body;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.watch(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: IconButton(
              onPressed: () => AppNavigator.openNotifications(context),
              icon: Badge(
                isLabelVisible: controller.unreadNotificationCount > 0,
                label: Text('${controller.unreadNotificationCount}'),
                child: const Icon(Icons.notifications_none_rounded),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: floatingActionButton,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF9FCFB), Color(0xFFF3FAF8)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
            children: [
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              body,
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentTab.index,
        onDestinationSelected: (index) {
          AppNavigator.goToTab(
            context,
            from: currentTab,
            target: AppTab.values[index],
          );
        },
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
