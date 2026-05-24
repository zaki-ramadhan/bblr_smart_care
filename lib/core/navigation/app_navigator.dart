import 'package:flutter/material.dart';

import '../../features/shell/presentation/pages/root_tab_page.dart';
import 'app_router.dart';
import 'app_tab.dart';

abstract final class AppNavigator {
  static Future<void> openNotifications(BuildContext context) {
    return Navigator.of(context).push(AppRouter.buildNotificationsRoute());
  }
}
