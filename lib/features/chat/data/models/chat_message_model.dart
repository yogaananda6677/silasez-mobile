import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/chat_message_entity.dart';

part 'chat_message_model.g.dart';

@JsonSerializable()
class ChatMessageModel {
  final String id;

  @JsonKey(name: 'room_id')
  final String roomId;

  @JsonKey(name: 'sender_id')
  final String? senderId;

  final String? message;

  @JsonKey(name: 'attachment_url')
  final String? attachmentUrl;

  @JsonKey(name: 'message_type')
  final String messageType;

  @JsonKey(name: 'is_read')
  final bool isRead;

  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  const ChatMessageModel({
    required this.id,
    required this.roomId,
    required this.senderId,
    required this.message,
    required this.attachmentUrl,
    required this.messageType,
    required this.isRead,
    required this.createdAt,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) =>
      _$ChatMessageModelFromJson(json);

  Map<String, dynamic> toJson() => _$ChatMessageModelToJson(this);

  ChatMessageEntity toEntity() => ChatMessageEntity(
    id: id,
    roomId: roomId,
    senderId: senderId,
    message: message,
    attachmentUrl: attachmentUrl,
    messageType: messageType,
    isRead: isRead,
    createdAt: createdAt,
  );
}
