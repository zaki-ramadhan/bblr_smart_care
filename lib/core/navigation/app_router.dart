import 'package:flutter/material.dart';
import 'package:page_transition/page_transition.dart';

import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/notifications/presentation/pages/notification_center_page.dart';
import '../../features/shell/presentation/pages/root_tab_page.dart';
import '../../features/weight/presentation/pages/weight_history_page.dart';
import 'app_tab.dart';

abstract final class AppRouter {
  static Route<void> buildRegisterRoute() {
    return PageTransition<void>(
      type: PageTransitionType.fade,
      duration: const Duration(milliseconds: 250),
      reverseDuration: const Duration(milliseconds: 200),
      child: const RegisterPage(),
    );
  }

  static Route<void> buildNotificationsRoute() {
    return PageTransition<void>(
      type: PageTransitionType.rightToLeft,
      duration: const Duration(milliseconds: 210),
      reverseDuration: const Duration(milliseconds: 180),
      child: const NotificationCenterPage(),
    );
  }

  static Route<void> buildWeightHistoryRoute() {
    return PageTransition<void>(
      type: PageTransitionType.rightToLeft,
      duration: const Duration(milliseconds: 210),
      reverseDuration: const Duration(milliseconds: 180),
      child: const WeightHistoryPage(),
    );
  }
}
