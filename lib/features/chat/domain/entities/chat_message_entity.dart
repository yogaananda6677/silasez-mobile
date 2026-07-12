/// `message_type` dari backend: "text" | "image" | "file"
/// (lihat `app/core/enums.py` -> MessageType).
class ChatMessageEntity {
  final String id;
  final String roomId;

  /// null berarti pesan dari AI (lihat `chat_service.send_ai_message`,
  /// `sender_id=None` untuk balasan AI).
  final String? senderId;

  final String? message;
  final String? attachmentUrl;
  final String messageType;
  final bool isRead;
  final DateTime createdAt;

  const ChatMessageEntity({
    required this.id,
    required this.roomId,
    required this.senderId,
    required this.message,
    required this.attachmentUrl,
    required this.messageType,
    required this.isRead,
    required this.createdAt,
  });

  bool get isFromAi => senderId == null;
}
