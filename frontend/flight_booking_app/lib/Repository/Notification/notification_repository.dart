import '../../Models/notification_model.dart';

abstract class NotificationRepository {
  Future<({List<NotificationModel> items, int unreadCount})> getNotifications();
  Future<void> markAsRead(String id);
  Future<void> markAllAsRead();
  Future<void> deleteNotification(String id);
  Future<void> clearAll();
}