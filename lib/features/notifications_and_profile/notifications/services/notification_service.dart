import '../data/notifications_mock_data.dart';
import '../models/notification_model.dart';

class NotificationService {
  List<NotificationModel> getNotifications() => List.of(notificationsMockData);

  List<NotificationModel> markAllAsRead(List<NotificationModel> items) {
    return items.map((n) => n.copyWith(isRead: true)).toList();
  }
}
