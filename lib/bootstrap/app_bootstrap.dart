import '../data/repositories/care_repository.dart';
import '../data/repositories/dummy_care_repository.dart';
import '../services/notification/app_notification_service.dart';
import '../services/notification/local_notification_service.dart';

class AppBootstrap {
  const AppBootstrap({
    required this.repository,
    required this.notificationService,
  });

  const AppBootstrap.local()
    : repository = const DummyCareRepository(),
      notificationService = const LocalNotificationService();

  final CareRepository repository;
  final AppNotificationService notificationService;
}
