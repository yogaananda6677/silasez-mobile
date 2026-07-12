import 'dart:async';

import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../../features/notification/domain/notification_entity.dart';
import '../network/api_endpoints.dart';
import 'local_notification_service.dart';

class PushNotificationService {
  final Dio _dio;
  StreamSubscription<String>? _tokenSubscription;
  StreamSubscription<RemoteMessage>? _messageSubscription;

  PushNotificationService(this._dio) {
    _messageSubscription = FirebaseMessaging.onMessage.listen(_showForeground);
    _tokenSubscription = FirebaseMessaging.instance.onTokenRefresh.listen(
      (_) => syncToken(),
    );
  }

  Future<void> syncToken() async {
    try {
      await FirebaseMessaging.instance.requestPermission();
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null || token.isEmpty) return;
      await _dio.post(
        ApiEndpoints.notificationDevices,
        data: {'token': token, 'platform': 'android'},
      );
    } catch (_) {
      // Registrasi akan dicoba lagi saat sesi dicek/login berikutnya atau
      // ketika Firebase melakukan refresh token.
    }
  }

  Future<void> unregisterToken() async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null || token.isEmpty) return;
      await _dio.delete(
        ApiEndpoints.notificationDevices,
        data: {'token': token, 'platform': 'android'},
      );
    } catch (_) {
      // Logout tetap harus dapat berjalan ketika jaringan sedang tidak ada.
    }
  }

  Future<void> _showForeground(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;
    await LocalNotificationService.instance.show(
      NotificationEntity(
        id:
            message.messageId ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        title: notification.title ?? 'SilaseZ',
        message: notification.body ?? '',
        type: message.data['type'] ?? 'info',
        category: message.data['category'] ?? 'system',
        isRead: false,
        createdAt: DateTime.now(),
      ),
    );
  }

  void dispose() {
    _tokenSubscription?.cancel();
    _messageSubscription?.cancel();
  }
}
