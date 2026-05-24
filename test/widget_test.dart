import 'package:bblr_smart_care/app.dart';
import 'package:bblr_smart_care/bootstrap/app_bootstrap.dart';
import 'package:bblr_smart_care/data/models/reminder_setting.dart';
import 'package:bblr_smart_care/data/repositories/dummy_care_repository.dart';
import 'package:bblr_smart_care/services/notification/app_notification_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  testWidgets('navigates from splash to login', (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;

    await tester.pumpWidget(
      const BblrSmartCareApp(
        bootstrap: AppBootstrap(
          repository: DummyCareRepository(),
          notificationService: _FakeNotificationService(),
        ),
      ),
    );
    
    // Check for Splash screen initially
    expect(find.text('BBLR Smart Care'), findsOneWidget);
    
    // Wait for the simulated auth check delay (2 seconds)
    await tester.pumpAndSettle(const Duration(seconds: 2));

    // Should now be on Login Page
    expect(find.text('Selamat Datang'), findsOneWidget);
    expect(find.text('Masuk'), findsAtLeastNWidgets(1));
  });
}

class _FakeNotificationService implements AppNotificationService {
  const _FakeNotificationService();

  @override
  Future<void> cancelDailyReminder() async {}

  @override
  Future<void> initialize() async {}

  @override
  Future<void> requestPermissions() async {}

  @override
  Future<void> scheduleDailyReminder(ReminderSetting setting) async {}
}
