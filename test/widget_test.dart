import 'package:bblr_smart_care/app.dart';
import 'package:bblr_smart_care/bootstrap/app_bootstrap.dart';
import 'package:bblr_smart_care/data/models/reminder_setting.dart';
import 'package:bblr_smart_care/data/repositories/dummy_care_repository.dart';
import 'package:bblr_smart_care/services/notification/app_notification_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  testWidgets('renders five-tab shell', (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;

    await tester.pumpWidget(
      const BblrSmartCareApp(
        bootstrap: AppBootstrap(
          repository: DummyCareRepository(),
          notificationService: _FakeNotificationService(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('BBLR Smart Care'), findsOneWidget);
    expect(find.text('Beranda'), findsAtLeastNWidgets(1));
    expect(find.text('Input BB'), findsOneWidget);
    expect(find.text('Grafik'), findsOneWidget);
    expect(find.text('Pengingat'), findsOneWidget);
    expect(find.text('Alert'), findsOneWidget);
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
