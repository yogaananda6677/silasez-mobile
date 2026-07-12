import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/state/request_state.dart';
import '../../domain/entities/chat_room_entity.dart';
import 'chat_providers.dart';
import 'chat_room_list_notifier.dart';

/// State khusus untuk aksi "buat/buka room dengan pakar" dari modal.
/// Dipisah dari [ChatRoomListNotifier] supaya loading di tombol modal
/// tidak bentrok dengan loading list utama.
class CreateRoomNotifier extends StateNotifier<RequestState<ChatRoomEntity>> {
  final Ref _ref;

  CreateRoomNotifier(this._ref) : super(const RequestInitial());

  Future<void> createRoomWithPakar(String pakarId) async {
    state = const RequestLoading();
    try {
      final repository = _ref.read(chatRepositoryProvider);
      final room = await repository.createRoomWithPakar(pakarId);

      // Sinkronkan list utama biar room baru langsung muncul.
      _ref.read(chatRoomListNotifierProvider.notifier).refresh();

      state = RequestSuccess(room);
    } on AppException catch (e) {
      state = RequestFailure(e.message);
    } catch (_) {
      state = const RequestFailure('Gagal membuat room chat dengan pakar.');
    }
  }

  void reset() => state = const RequestInitial();
}

final createRoomNotifierProvider =
    StateNotifierProvider<CreateRoomNotifier, RequestState<ChatRoomEntity>>((
      ref,
    ) {
      return CreateRoomNotifier(ref);
    });
