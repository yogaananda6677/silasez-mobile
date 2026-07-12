import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/state/request_state.dart';
import '../../domain/entities/chat_room_entity.dart';
import 'chat_providers.dart';

/// Daftar room chat (AI + pakar) milik user yang sedang login.
class ChatRoomListNotifier
    extends StateNotifier<RequestState<List<ChatRoomEntity>>> {
  final Ref _ref;

  ChatRoomListNotifier(this._ref) : super(const RequestInitial());

  List<ChatRoomEntity> _sorted(List<ChatRoomEntity> rooms) {
    // Room AI selalu di atas, sisanya diurutkan dari yang paling
    // baru ada aktivitas.
    final sorted = [...rooms];
    sorted.sort((a, b) {
      if (a.isAi != b.isAi) return a.isAi ? -1 : 1;
      final aTime = a.lastMessageAt ?? a.createdAt;
      final bTime = b.lastMessageAt ?? b.createdAt;
      return bTime.compareTo(aTime);
    });
    return sorted;
  }

  Future<void> loadRooms() async {
    state = const RequestLoading();
    try {
      final repository = _ref.read(chatRepositoryProvider);
      final rooms = await repository.getRooms();
      state = RequestSuccess(_sorted(rooms));
    } on AppException catch (e) {
      state = RequestFailure(e.message);
    } catch (_) {
      state = const RequestFailure('Gagal memuat daftar chat.');
    }
  }

  /// Dipanggil setelah room baru berhasil dibuat, biar list ke-refresh
  /// tanpa perlu keluar-masuk halaman.
  Future<void> refresh() => loadRooms();

  /// Refresh berkala (polling) buat halaman list selagi kebuka, tanpa
  /// balik ke [RequestLoading] dulu supaya list yang sudah tampil tidak
  /// "kedip" tiap beberapa detik. Kalau gagal, diamkan saja & pertahankan
  /// data terakhir yang masih valid — ini refresh latar belakang, bukan
  /// aksi eksplisit dari user.
  Future<void> refreshSilently() async {
    try {
      final repository = _ref.read(chatRepositoryProvider);
      final rooms = await repository.getRooms();
      state = RequestSuccess(_sorted(rooms));
    } catch (_) {
      // no-op
    }
  }
}

final chatRoomListNotifierProvider =
    StateNotifierProvider.autoDispose<
      ChatRoomListNotifier,
      RequestState<List<ChatRoomEntity>>
    >((ref) {
      return ChatRoomListNotifier(ref);
    });
