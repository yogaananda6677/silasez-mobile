import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../domain/entities/chat_room_entity.dart';

class ChatRoomTile extends StatelessWidget {
  final ChatRoomEntity room;
  final VoidCallback onTap;
  final String? currentUserRole;
  final String? currentUserId;

  const ChatRoomTile({
    super.key,
    required this.room,
    required this.onTap,
    required this.currentUserRole,
    required this.currentUserId,
  });

  String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    final h = local.hour.toString().padLeft(2, '0');
    final m = local.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final lastTime = room.lastMessageAt;
    final isLastMessageMine =
        room.lastMessageSenderId != null &&
        room.lastMessageSenderId == currentUserId;

    // Room AI tetap pakai ikon robot. Room pakar tampilkan foto profil
    // pakar kalau ada (`room.photoUrl`), fallback ke ikon headset kalau
    // belum upload foto — sebelumnya field ini tidak pernah diambil
    // sama sekali sehingga selalu tampil ikon statis.
    final counterpartPhoto = room.photoUrlFor(currentUserRole);
    final hasPhoto = counterpartPhoto != null && counterpartPhoto.isNotEmpty;

    return ListTile(
      leading: CircleAvatar(
        radius: 24,
        backgroundColor: room.isAi
            ? AppColors.darkGreen.withValues(alpha: 0.15)
            : AppColors.primary.withValues(alpha: 0.15),
        backgroundImage: hasPhoto
            ? NetworkImage(ApiEndpoints.resolveMediaUrl(counterpartPhoto))
            : null,
        child: hasPhoto
            ? null
            : Icon(
                room.isAi
                    ? Icons.smart_toy_outlined
                    : Icons.support_agent_rounded,
                color: room.isAi ? AppColors.darkGreen : AppColors.primary,
              ),
      ),
      title: Text(
        room.displayTitleFor(currentUserRole),
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        room.lastMessage ?? 'Mulai percakapan',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: room.unreadCount > 0
              ? AppColors.textPrimary
              : AppColors.textSecondary,
          fontSize: 13,
          fontWeight: room.unreadCount > 0
              ? FontWeight.w600
              : FontWeight.normal,
        ),
      ),
      trailing: lastTime == null
          ? null
          : SizedBox(
              width: 72,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _formatTime(lastTime),
                    style: TextStyle(
                      color: room.unreadCount > 0
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 5),
                  if (isLastMessageMine)
                    _ReadStatus(isRead: room.lastMessageIsRead == true)
                  else if (room.unreadCount > 0)
                    _UnreadBadge(count: room.unreadCount),
                ],
              ),
            ),
      onTap: onTap,
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  final int count;

  const _UnreadBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 21, minHeight: 21),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      alignment: Alignment.center,
      child: Text(
        count > 99 ? '99+' : '$count',
        style: const TextStyle(
          color: AppColors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _ReadStatus extends StatelessWidget {
  final bool isRead;

  const _ReadStatus({required this.isRead});

  @override
  Widget build(BuildContext context) {
    final color = isRead ? AppColors.primary : AppColors.textSecondary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          isRead ? Icons.done_all_rounded : Icons.done_rounded,
          size: 14,
          color: color,
        ),
        const SizedBox(width: 3),
        Text(
          isRead ? 'Dibaca' : 'Terkirim',
          style: TextStyle(fontSize: 9, color: color),
        ),
      ],
    );
  }
}
