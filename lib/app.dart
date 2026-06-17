import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'application/app_controller.dart';
import 'application/app_scope.dart';
import 'bootstrap/app_bootstrap.dart';
import 'core/navigation/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/scale_size.dart';
import 'features/admin/presentation/pages/admin_shell_page.dart';
import 'features/shell/presentation/pages/root_tab_page.dart';
import 'features/alerts/presentation/pages/alerts_page.dart';
import 'features/splash/presentation/pages/splash_page.dart';
import 'features/auth/presentation/pages/welcome_page.dart';
import 'services/upload_notification_service.dart';

class BblrSmartCareApp extends StatefulWidget {
  const BblrSmartCareApp({super.key, AppBootstrap? bootstrap})
    : bootstrap = bootstrap ?? const AppBootstrap.local();

  final AppBootstrap bootstrap;

  @override
  State<BblrSmartCareApp> createState() => _BblrSmartCareAppState();
}

class _BblrSmartCareAppState extends State<BblrSmartCareApp> {
  late final AppController _controller;
  bool _minSplashElapsed = false;

  @override
  void initState() {
    super.initState();
    _controller = AppController(
      repository: widget.bootstrap.repository,
      notificationService: widget.bootstrap.notificationService,
      repositoryFactory: widget.bootstrap.repositoryFactory,
    )..load();
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _minSplashElapsed = true);
    });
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
          final Widget home;
          if (_controller.authStatus == AuthStatus.initial || !_minSplashElapsed) {
            home = const SplashPage();
          } else if (_controller.authStatus == AuthStatus.unauthenticated) {
            home = const WelcomePage();
          } else if (_controller.userProfile.role == 'Admin') {
            home = const AdminShellPage();
          } else {
            home = const RootTabPage();
          }

          return MaterialApp(
            title: 'BBLR Smart Care',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            builder: (context, child) {
              final mediaQuery = MediaQuery.of(context);
              return MediaQuery(
                data: mediaQuery.copyWith(
                  textScaler: TextScaler.linear(
                    ScaleSize.textScaleFactor(context),
                  ),
                ),
                child: child!,
              );
            },
            navigatorKey: UploadNotificationService.instance.navigatorKey,
            scaffoldMessengerKey:
                UploadNotificationService.instance.scaffoldMessengerKey,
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
                '/consultation' => AppRouter.buildConsultationRoute(),
                _ => null,
              };
            },
          );
        },
      ),
    );
  }
}
