import 'package:flutter/material.dart';

import 'app_router.dart';

abstract final class AppNavigator {
  static Future<void> openNotifications(BuildContext context) {
    return Navigator.of(context).push(AppRouter.buildNotificationsRoute());
  }
}
