class NotificationEntity {
  final String id;
  final String title;
  final String message;
  final String type;
  final String category;
  final bool isRead;
  final DateTime createdAt;

  const NotificationEntity({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.category,
    required this.isRead,
    required this.createdAt,
  });
}

class NotificationData {
  final int unreadCount;
  final List<NotificationEntity> items;

  const NotificationData({required this.unreadCount, required this.items});
}
