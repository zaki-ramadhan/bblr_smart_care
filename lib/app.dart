import 'package:flutter/material.dart';

import 'application/app_controller.dart';
import 'application/app_scope.dart';
import 'bootstrap/app_bootstrap.dart';
import 'core/navigation/app_tab.dart';
import 'core/theme/app_theme.dart';
import 'features/shell/presentation/pages/root_tab_page.dart';

class BblrSmartCareApp extends StatefulWidget {
  const BblrSmartCareApp({super.key, AppBootstrap? bootstrap})
    : bootstrap = bootstrap ?? const AppBootstrap.local();

  final AppBootstrap bootstrap;

  @override
  State<BblrSmartCareApp> createState() => _BblrSmartCareAppState();
}

class _BblrSmartCareAppState extends State<BblrSmartCareApp> {
  late final AppController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AppController(
      repository: widget.bootstrap.repository,
      notificationService: widget.bootstrap.notificationService,
    )..load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: _controller,
      child: MaterialApp(
        title: 'BBLR Smart Care',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const RootTabPage(currentTab: AppTab.home),
      ),
    );
  }
}
