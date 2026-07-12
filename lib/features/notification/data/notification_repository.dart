import 'package:dio/dio.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../domain/notification_entity.dart';

class NotificationRepository {
  final Dio _dio;

  NotificationRepository(this._dio);

  Future<NotificationData> getNotifications() async {
    try {
      final response = await _dio.get(ApiEndpoints.notifications);
      final json = response.data as Map<String, dynamic>;
      return NotificationData(
        unreadCount: json['unread_count'] as int,
        items: (json['notifications'] as List<dynamic>)
            .map((item) => _fromJson(item as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (error) {
      throw DioClient.mapDioException(error);
    }
  }

  Future<void> markRead(String id) async {
    try {
      await _dio.patch(ApiEndpoints.notificationRead(id));
    } on DioException catch (error) {
      throw DioClient.mapDioException(error);
    }
  }

  Future<void> markAllRead() async {
    try {
      await _dio.patch(ApiEndpoints.notificationsReadAll);
    } on DioException catch (error) {
      throw DioClient.mapDioException(error);
    }
  }

  NotificationEntity _fromJson(Map<String, dynamic> json) {
    return NotificationEntity(
      id: json['id'] as String,
      title: json['title'] as String,
      message: json['message'] as String,
      type: json['type'] as String,
      category: json['category'] as String? ?? 'system',
      isRead: json['is_read'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
    );
  }
}
