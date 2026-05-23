enum NotificationChannel { inApp, push, localReminder }

class CareNotification {
  const CareNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
    required this.channel,
    this.unread = true,
  });

  final String id;
  final String title;
  final String message;
  final DateTime createdAt;
  final NotificationChannel channel;
  final bool unread;

  CareNotification copyWith({bool? unread}) {
    return CareNotification(
      id: id,
      title: title,
      message: message,
      createdAt: createdAt,
      channel: channel,
      unread: unread ?? this.unread,
    );
  }
}
