import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../domain/entities/chat_message_entity.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessageEntity message;
  final bool isMine;

  const ChatBubble({super.key, required this.message, required this.isMine});

  String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    final h = local.hour.toString().padLeft(2, '0');
    final m = local.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final bubbleColor = isMine ? AppColors.primary : AppColors.white;
    final textColor = isMine ? AppColors.white : AppColors.textPrimary;

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(14),
            topRight: const Radius.circular(14),
            bottomLeft: Radius.circular(isMine ? 14 : 2),
            bottomRight: Radius.circular(isMine ? 2 : 14),
          ),
          boxShadow: [
            if (!isMine)
              BoxShadow(
                color: AppColors.black.withValues(alpha: 0.06),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (message.isFromAi && !isMine)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  'AI Assistant',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkGreen,
                  ),
                ),
              ),
            _MessageContent(
              message: message,
              textColor: textColor,
              renderMarkdown: !isMine,
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _formatTime(message.createdAt),
                  style: TextStyle(
                    fontSize: 10,
                    color: isMine
                        ? AppColors.white.withValues(alpha: 0.7)
                        : AppColors.textSecondary,
                  ),
                ),
                // Status baca cuma relevan buat bubble pesan kita sendiri.
                // `is_read` sudah dikirim backend (auto ke-update lewat
                // `mark_as_read` tiap lawan bicara membuka room ini),
                // sebelumnya cuma tidak pernah dipakai di sini.
                if (isMine) ...[
                  const SizedBox(width: 4),
                  Icon(
                    message.isRead
                        ? Icons.done_all_rounded
                        : Icons.done_rounded,
                    size: 14,
                    color: message.isRead
                        ? AppColors.white
                        : AppColors.white.withValues(alpha: 0.7),
                  ),
                  const SizedBox(width: 3),
                  Text(
                    message.isRead ? 'Dibaca' : 'Terkirim',
                    style: TextStyle(
                      fontSize: 9,
                      color: AppColors.white.withValues(alpha: .82),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageContent extends StatelessWidget {
  final ChatMessageEntity message;
  final Color textColor;
  final bool renderMarkdown;

  const _MessageContent({
    required this.message,
    required this.textColor,
    required this.renderMarkdown,
  });

  @override
  Widget build(BuildContext context) {
    final attachment = message.attachmentUrl;
    if (message.messageType == 'image' && attachment != null) {
      final url = ApiEndpoints.resolveMediaUrl(attachment);
      return GestureDetector(
        onTap: () =>
            launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(
            url,
            width: 230,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, progress) => progress == null
                ? child
                : const SizedBox(
                    width: 230,
                    height: 150,
                    child: Center(child: CircularProgressIndicator()),
                  ),
            errorBuilder: (_, _, _) => const SizedBox(
              width: 230,
              height: 120,
              child: Center(child: Icon(Icons.broken_image_outlined)),
            ),
          ),
        ),
      );
    }

    if ((message.messageType == 'video' || message.messageType == 'file') &&
        attachment != null) {
      final url = ApiEndpoints.resolveMediaUrl(attachment);
      return InkWell(
        onTap: () =>
            launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              message.messageType == 'video'
                  ? Icons.play_circle_outline_rounded
                  : Icons.description_outlined,
              color: textColor,
              size: 30,
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                message.message ??
                    (message.messageType == 'video' ? 'Video' : 'Dokumen'),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: textColor),
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.open_in_new_rounded, size: 16, color: textColor),
          ],
        ),
      );
    }

    if (!renderMarkdown) {
      return Text(
        message.message ?? '',
        style: TextStyle(color: textColor, fontSize: 14),
      );
    }

    return MarkdownBody(
      data: message.message ?? '',
      selectable: true,
      styleSheet: MarkdownStyleSheet(
        p: TextStyle(color: textColor, fontSize: 14, height: 1.35),
        strong: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        listBullet: TextStyle(color: textColor, fontSize: 14),
        blockSpacing: 8,
        listIndent: 18,
      ),
    );
  }
}
