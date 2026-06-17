import 'package:bblr_smart_care/app.dart';
import 'package:bblr_smart_care/bootstrap/app_bootstrap.dart';
import 'package:bblr_smart_care/data/models/care_notification.dart';
import 'package:bblr_smart_care/data/models/reminder_setting.dart';
import 'package:bblr_smart_care/data/repositories/dummy_care_repository.dart';
import 'package:bblr_smart_care/services/notification/app_notification_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  testWidgets('navigates from splash to main shell in local mode', (
    tester,
  ) async {
    GoogleFonts.config.allowRuntimeFetching = false;

    await tester.pumpWidget(
      const BblrSmartCareApp(
        bootstrap: AppBootstrap(
          repository: DummyCareRepository(),
          notificationService: _FakeNotificationService(),
        ),
      ),
    );

    expect(find.text('BBLR Smart Care'), findsOneWidget);

    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.text('Beranda'), findsAtLeastNWidgets(1));
    expect(find.text('Input BB'), findsOneWidget);
  });
}

class _FakeNotificationService implements AppNotificationService {
  const _FakeNotificationService();

  @override
  Future<void> bindCurrentUser({
    required String userId,
    String? babyId,
  }) async {}

  @override
  Future<void> cancelDailyReminder() async {}

  @override
  Future<void> initialize() async {}

  @override
  Future<void> requestPermissions() async {}

  @override
  Future<void> scheduleDailyReminder(ReminderSetting setting) async {}

  @override
  Future<void> showInstantNotification({
    required String title,
    required String body,
    required NotificationChannel channel,
  }) async {}

  @override
  Future<void> unbindCurrentUser() async {}

  @override
  Future<void> initializeRemoteMessaging() async {}
}
