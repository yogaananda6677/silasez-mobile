import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../features/notification/domain/notification_entity.dart';

class LocalNotificationService {
  LocalNotificationService._();

  static final instance = LocalNotificationService._();
  final _plugin = FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  Future<void> show(NotificationEntity item) {
    final channel = _channel(item.category);
    return _plugin.show(
      item.id.hashCode & 0x7fffffff,
      item.title,
      item.message,
      NotificationDetails(
        android: AndroidNotificationDetails(
          channel.$1,
          channel.$2,
          channelDescription: channel.$3,
          importance: item.type == 'danger' ? Importance.max : Importance.high,
          priority: item.type == 'danger' ? Priority.max : Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
    );
  }

  (String, String, String) _channel(String category) => switch (category) {
    'chat' => ('silasez_chat', 'Chat', 'Pesan baru dari peternak atau pakar'),
    'device' => (
      'silasez_device',
      'Perangkat',
      'Registrasi dan status perangkat sensor',
    ),
    'fermentation' => (
      'silasez_fermentation',
      'Fermentasi',
      'Kondisi dan klasifikasi fermentasi',
    ),
    _ => ('silasez_system', 'Sistem', 'Informasi sistem SilaseZ'),
  };
}
