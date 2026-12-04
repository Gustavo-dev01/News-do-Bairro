enum NotificationCategory { security, update, poll, weather, community }

class NotificationItem {
  final String id;
  final String title;
  final String message;
  final String timeAgo;
  final String section; // 'Hoje', 'Esta Semana'
  final NotificationCategory category;
  final String badgeText;
  bool isRead;
  final String? targetRoute;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.timeAgo,
    required this.section,
    required this.category,
    required this.badgeText,
    this.isRead = false,
    this.targetRoute,
  });
}
