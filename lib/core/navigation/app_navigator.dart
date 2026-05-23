import 'package:flutter/material.dart';

import 'app_router.dart';
import 'app_tab.dart';

abstract final class AppNavigator {
  static Future<void> goToTab(
    BuildContext context, {
    required AppTab from,
    required AppTab target,
  }) async {
    if (from == target) {
      return;
    }

    await Navigator.of(
      context,
    ).pushReplacement(AppRouter.buildTabRoute(target: target, from: from));
  }

  static Future<void> openNotifications(BuildContext context) {
    return Navigator.of(context).push(AppRouter.buildNotificationsRoute());
  }
}
