enum NotificationType {
  approved,
  assigned,
  collected,
  completed,
  pointsCredited,
  redemption,
  general,
}

class AppNotification {
  final String id;
  final String userId;
  final String title;
  final String message;
  final NotificationType type;
  final DateTime createdAt;
  final bool isRead;

  /// Pickup id to open when the notification is tapped.
  final String? requestId;

  const AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    required this.createdAt,
    this.isRead = false,
    this.requestId,
  });

  AppNotification markRead() => AppNotification(
        id: id,
        userId: userId,
        title: title,
        message: message,
        type: type,
        createdAt: createdAt,
        isRead: true,
        requestId: requestId,
      );
}
