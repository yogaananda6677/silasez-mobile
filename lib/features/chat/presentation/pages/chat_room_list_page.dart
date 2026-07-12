import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/state/request_state.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../auth/presentation/providers/session_notifier.dart';
import '../../domain/entities/chat_room_entity.dart';
import '../providers/chat_room_list_notifier.dart';
import '../widgets/chat_room_tile.dart';
import '../widgets/pakar_picker_modal.dart';

const String _rolePeternak = 'peternak';

class ChatRoomListPage extends ConsumerStatefulWidget {
  const ChatRoomListPage({super.key});

  @override
  ConsumerState<ChatRoomListPage> createState() => _ChatRoomListPageState();
}

class _ChatRoomListPageState extends ConsumerState<ChatRoomListPage> {
  /// Halaman daftar chat mencakup banyak room sekaligus, jadi tidak
  /// praktis dibuka WebSocket per room di sini (beda dengan halaman
  /// percakapan). Sebagai gantinya, list di-refresh berkala selagi
  /// halaman ini terlihat supaya last message & urutan room tetap
  /// kebaruan tanpa user harus tarik-refresh manual tiap saat.
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(chatRoomListNotifierProvider.notifier).loadRooms();
    });

    _pollTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      ref.read(chatRoomListNotifierProvider.notifier).refreshSilently();
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  void _openPakarPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const PakarPickerModal(),
    );
  }

  void _openRoom(ChatRoomEntity room) {
    context.push(AppRouter.chatConversation, extra: room);
  }

  @override
  Widget build(BuildContext context) {
    final roomsState = ref.watch(chatRoomListNotifierProvider);

    final sessionState = ref.watch(sessionNotifierProvider);
    final role = switch (sessionState) {
      RequestSuccess(:final data) => data?.role,
      _ => null,
    };
    final isPeternak = role == _rolePeternak;
    final currentUserId = switch (sessionState) {
      RequestSuccess(:final data) => data?.id,
      _ => null,
    };

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Chat')),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(chatRoomListNotifierProvider.notifier).refresh(),
        child: AsyncStateView<List<ChatRoomEntity>>(
          state: roomsState,
          onRetry: () =>
              ref.read(chatRoomListNotifierProvider.notifier).loadRooms(),
          isEmpty: (data) => data.isEmpty,
          onSuccess: (context, rooms) {
            return ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: rooms.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final room = rooms[index];
                return ChatRoomTile(
                  room: room,
                  currentUserRole: role,
                  currentUserId: currentUserId,
                  onTap: () => _openRoom(room),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: isPeternak
          ? FloatingActionButton.extended(
              onPressed: _openPakarPicker,
              icon: const Icon(Icons.support_agent_rounded),
              label: const Text('Tanya Pakar'),
            )
          : null,
    );
  }
}
