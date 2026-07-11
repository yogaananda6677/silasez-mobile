import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../domain/entities/chat_room_entity.dart';

class ChatRoomTile extends StatelessWidget {
  final ChatRoomEntity room;
  final VoidCallback onTap;

  const ChatRoomTile({super.key, required this.room, required this.onTap});

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final lastTime = room.lastMessageAt;

    // Room AI tetap pakai ikon robot. Room pakar tampilkan foto profil
    // pakar kalau ada (`room.photoUrl`), fallback ke ikon headset kalau
    // belum upload foto — sebelumnya field ini tidak pernah diambil
    // sama sekali sehingga selalu tampil ikon statis.
    final hasPhoto = !room.isAi && room.photoUrl != null && room.photoUrl!.isNotEmpty;

    return ListTile(
      leading: CircleAvatar(
        radius: 24,
        backgroundColor: room.isAi
            ? AppColors.darkGreen.withValues(alpha: 0.15)
            : AppColors.primary.withValues(alpha: 0.15),
        backgroundImage: hasPhoto
            ? NetworkImage(ApiEndpoints.resolveMediaUrl(room.photoUrl!))
            : null,
        child: hasPhoto
            ? null
            : Icon(
                room.isAi ? Icons.smart_toy_outlined : Icons.support_agent_rounded,
                color: room.isAi ? AppColors.darkGreen : AppColors.primary,
              ),
      ),
      title: Text(
        room.displayTitle,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        room.lastMessage ?? 'Mulai percakapan',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
      ),
      trailing: lastTime != null
          ? Text(
        _formatTime(lastTime),
        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
      )
          : null,
      onTap: onTap,
    );
  }
}