import 'package:flutter/material.dart';
import 'package:page_transition/page_transition.dart';

import '../../features/notifications/presentation/pages/notification_center_page.dart';
import '../../features/shell/presentation/pages/root_tab_page.dart';
import 'app_tab.dart';

abstract final class AppRouter {
  static Route<void> buildTabRoute({
    required AppTab target,
    required AppTab from,
  }) {
    final type = target.index >= from.index
        ? PageTransitionType.rightToLeft
        : PageTransitionType.leftToRight;

    return PageTransition<void>(
      type: type,
      duration: const Duration(milliseconds: 260),
      reverseDuration: const Duration(milliseconds: 220),
      child: RootTabPage(currentTab: target),
    );
  }

  static Route<void> buildNotificationsRoute() {
    return PageTransition<void>(
      type: PageTransitionType.rightToLeftWithFade,
      duration: const Duration(milliseconds: 260),
      reverseDuration: const Duration(milliseconds: 220),
      child: const NotificationCenterPage(),
    );
  }
}
