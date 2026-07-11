import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/state/request_state.dart';
import '../../domain/entities/chat_message_entity.dart';
import 'chat_providers.dart';

/// State gabungan untuk 1 layar percakapan: daftar pesan + status
/// "sedang mengirim" (dipisah supaya tombol kirim bisa loading sendiri
/// tanpa bikin seluruh daftar pesan ikut ke-reset ke Loading).
class ChatConversationState {
  final RequestState<List<ChatMessageEntity>> messages;
  final bool isSending;
  final String? sendError;

  const ChatConversationState({
    this.messages = const RequestInitial(),
    this.isSending = false,
    this.sendError,
  });

  ChatConversationState copyWith({
    RequestState<List<ChatMessageEntity>>? messages,
    bool? isSending,
    String? sendError,
  }) {
    return ChatConversationState(
      messages: messages ?? this.messages,
      isSending: isSending ?? this.isSending,
      sendError: sendError,
    );
  }
}

class ChatConversationNotifier extends StateNotifier<ChatConversationState> {
  final Ref _ref;
  final String roomId;
  Timer? _refetchDebounce;

  ChatConversationNotifier(this._ref, this.roomId)
      : super(const ChatConversationState());

  /// Dipanggil dari [ChatConversationPage] setiap ada event `new_message`
  /// lewat WebSocket (lihat [ChatSocketService]) — yaitu tiap ada pesan
  /// baru masuk ke room ini di backend, entah dari peternak, pakar,
  /// ataupun balasan AI (broadcast dari `manager.broadcast()` di
  /// `chat_service.py`). Di-debounce dikit biar kalau beberapa event
  /// nyampe beruntun (mis. pesan user + balasan AI di room AI) gak
  /// nembak `getMessages` berkali-kali dalam waktu berdekatan, dan
  /// sengaja TIDAK balik ke [RequestLoading] dulu supaya daftar pesan
  /// yang sudah tampil tidak "kedip" tiap ada pesan masuk.
  void onRealtimeMessage() {
    _refetchDebounce?.cancel();
    _refetchDebounce = Timer(const Duration(milliseconds: 300), _silentRefetch);
  }

  Future<void> _silentRefetch() async {
    if (state.messages is! RequestSuccess<List<ChatMessageEntity>>) {
      return loadMessages();
    }
    try {
      final repository = _ref.read(chatRepositoryProvider);
      final messages = await repository.getMessages(roomId);
      state = state.copyWith(messages: RequestSuccess(messages));
    } catch (_) {
      // Diamkan saja - ini refresh latar belakang, jangan ganggu user
      // dengan error state kalau yang sebelumnya masih valid.
    }
  }

  @override
  void dispose() {
    _refetchDebounce?.cancel();
    super.dispose();
  }

  Future<void> loadMessages() async {
    state = state.copyWith(messages: const RequestLoading());
    try {
      final repository = _ref.read(chatRepositoryProvider);
      final messages = await repository.getMessages(roomId);
      state = state.copyWith(messages: RequestSuccess(messages));
    } on AppException catch (e) {
      state = state.copyWith(messages: RequestFailure(e.message));
    } catch (_) {
      state = state.copyWith(
        messages: const RequestFailure('Gagal memuat pesan.'),
      );
    }
  }

  /// Kirim pesan lalu refetch seluruh daftar pesan. Sengaja refetch
  /// (bukan cuma append lokal) karena untuk room AI, response endpoint
  /// mengembalikan BALASAN AI, bukan pesan kita sendiri — refetch adalah
  /// cara paling aman untuk memastikan urutan & isi pesan selalu sinkron
  /// dengan server (pesan kita + balasan AI kalau ada).
  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty || state.isSending) return;

    state = state.copyWith(isSending: true, sendError: null);
    try {
      final repository = _ref.read(chatRepositoryProvider);
      await repository.sendMessage(roomId: roomId, message: text.trim());
      final messages = await repository.getMessages(roomId);
      state = state.copyWith(
        messages: RequestSuccess(messages),
        isSending: false,
      );
    } on AppException catch (e) {
      state = state.copyWith(isSending: false, sendError: e.message);
    } catch (_) {
      state = state.copyWith(
        isSending: false,
        sendError: 'Gagal mengirim pesan.',
      );
    }
  }
}


final chatConversationNotifierProvider = StateNotifierProvider.family<
    ChatConversationNotifier,
    ChatConversationState,
    String>(
      (ref, roomId) {
    return ChatConversationNotifier(ref, roomId);
  },
);