import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'application/app_controller.dart';
import 'application/app_scope.dart';
import 'bootstrap/app_bootstrap.dart';
import 'core/navigation/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/shell/presentation/pages/root_tab_page.dart';
import 'features/alerts/presentation/pages/alerts_page.dart';
import 'features/splash/presentation/pages/splash_page.dart';
import 'features/auth/presentation/pages/login_page.dart';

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
      repositoryFactory: widget.bootstrap.repositoryFactory,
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
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, child) {
          final home = switch (_controller.authStatus) {
            AuthStatus.initial => const SplashPage(),
            AuthStatus.authenticated => const RootTabPage(),
            AuthStatus.unauthenticated => const LoginPage(),
          };

          return MaterialApp(
            title: 'BBLR Smart Care',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            locale: const Locale('id', 'ID'),
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            supportedLocales: const [Locale('id', 'ID'), Locale('en')],
            home: home,
            onGenerateRoute: (settings) {
              return switch (settings.name) {
                '/alerts' => MaterialPageRoute(
                    builder: (_) => const AlertsPage()),
                '/education' => AppRouter.buildEducationRoute(),
                '/admin/education' => AppRouter.buildAdminEducationRoute(),
                _ => null,
              };
            },
          );
        },
      ),
    );
  }
}
