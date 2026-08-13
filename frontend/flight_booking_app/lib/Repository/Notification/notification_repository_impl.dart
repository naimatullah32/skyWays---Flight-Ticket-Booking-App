import '../../Data/Network/base_api_service.dart';
import '../../Models/notification_model.dart';
import '../../Utils/AppUrls/app_urls.dart';
import 'notification_repository.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final BaseApiService _api;

  NotificationRepositoryImpl({required BaseApiService api}) : _api = api;

  @override
  Future<({List<NotificationModel> items, int unreadCount})>
  getNotifications() async {
    final response = await _api.get(AppUrls.notifications);
    final data = response['data'] as Map<String, dynamic>;

    final items = (data['notifications'] as List)
        .map((e) => NotificationModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    return (
    items: items,
    unreadCount: (data['unreadCount'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  Future<void> markAsRead(String id) =>
      _api.put(AppUrls.readNotification(id));

  @override
  Future<void> markAllAsRead() => _api.put(AppUrls.readAllNotifications);

  @override
  Future<void> deleteNotification(String id) =>
      _api.delete(AppUrls.deleteNotification(id));

  @override
  Future<void> clearAll() => _api.delete(AppUrls.clearNotifications);
}