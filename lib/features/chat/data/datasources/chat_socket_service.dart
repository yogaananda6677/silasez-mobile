import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/utils/app_logger.dart';

/// Wrapper koneksi WebSocket untuk 1 room chat.
///
/// Backend broadcast event lewat `manager.broadcast()` (lihat
/// `app/services/chat_service.py`) setiap ada pesan baru masuk ke room
/// (baik dari peternak, pakar, maupun balasan AI), formatnya:
/// ```json
/// {"type": "new_message", "message": "...", "sender_id": "...", "room_id": "..."}
/// ```
/// Sebelumnya endpoint ini (`/ws/chat/{room_id}`, lihat
/// `app/websocket/routes.py`) sudah ada di backend tapi tidak pernah
/// dipakai dari sisi app, jadi chat tidak pernah realtime. Service ini
/// yang menyambungkannya.
///
/// Didesain "dumb on purpose": tiap event yang masuk cukup dipakai
/// sebagai sinyal "ada pesan baru, refetch dari REST", bukan langsung
/// dirender dari payload socket. Alasannya payload broadcast belum
/// membawa `id`/`created_at`/`is_read` pesan, jadi refetch lewat REST
/// (yang sudah pasti konsisten & sekaligus men-trigger `mark_as_read`
/// di backend) lebih aman daripada coba menyusun ulang entity secara
/// manual di client.
class ChatSocketService {
  WebSocketChannel? _channel;
  StreamSubscription? _subscription;
  Timer? _reconnectTimer;
  String? _roomId;
  bool _manuallyClosed = false;

  final _messageEventController = StreamController<void>.broadcast();

  /// Emit setiap kali ada event `new_message` dari server.
  Stream<void> get onNewMessage => _messageEventController.stream;

  void connect(String roomId) {
    _roomId = roomId;
    _manuallyClosed = false;
    _open();
  }

  void _open() {
    if (_roomId == null || _manuallyClosed) return;

    try {
      final uri = Uri.parse(ApiEndpoints.chatSocket(_roomId!));
      _channel = WebSocketChannel.connect(uri);

      _subscription = _channel!.stream.listen(
        (raw) {
          try {
            final data = jsonDecode(raw as String) as Map<String, dynamic>;
            if (data['type'] == 'new_message') {
              _messageEventController.add(null);
            }
          } catch (e) {
            AppLogger.e('ChatSocketService: payload tidak valid', e);
          }
        },
        onError: (e) {
          AppLogger.e('ChatSocketService: koneksi error, mencoba reconnect', e);
          _scheduleReconnect();
        },
        onDone: () {
          if (!_manuallyClosed) _scheduleReconnect();
        },
        cancelOnError: true,
      );
    } catch (e) {
      AppLogger.e('ChatSocketService: gagal connect, mencoba reconnect', e);
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    if (_manuallyClosed) return;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 3), _open);
  }

  void disconnect() {
    _manuallyClosed = true;
    _reconnectTimer?.cancel();
    _subscription?.cancel();
    _channel?.sink.close();
    _channel = null;
  }

  void dispose() {
    disconnect();
    _messageEventController.close();
  }
}
