import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/chat_room_entity.dart';

part 'chat_room_model.g.dart';

@JsonSerializable()
class ChatRoomModel {
  final String id;

  @JsonKey(name: 'peternak_id')
  final String peternakId;

  @JsonKey(name: 'pakar_id')
  final String? pakarId;

  final String? title;

  @JsonKey(name: 'is_ai')
  final bool isAi;

  @JsonKey(name: 'is_closed')
  final bool isClosed;

  @JsonKey(name: 'last_message')
  final String? lastMessage;

  @JsonKey(name: 'last_message_at')
  final DateTime? lastMessageAt;

  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  /// Foto profil pakar lawan bicara. Field ini `null` sampai backend
  /// menambahkan `pakar_photo_url` di `ChatRoomResponse` (lihat
  /// `app/schemas/chat_room.py`) — sengaja dibuat opsional/nullable
  /// supaya parsing tidak error walau backend belum kirim field ini.
  @JsonKey(name: 'pakar_photo_url')
  final String? photoUrl;

  @JsonKey(name: 'peternak_photo_url')
  final String? peternakPhotoUrl;

  @JsonKey(name: 'peternak_name')
  final String? peternakName;

  @JsonKey(name: 'pakar_name')
  final String? pakarName;

  @JsonKey(name: 'unread_count', defaultValue: 0)
  final int unreadCount;

  @JsonKey(name: 'last_message_sender_id')
  final String? lastMessageSenderId;

  @JsonKey(name: 'last_message_is_read')
  final bool? lastMessageIsRead;

  const ChatRoomModel({
    required this.id,
    required this.peternakId,
    required this.pakarId,
    required this.title,
    required this.isAi,
    required this.isClosed,
    required this.lastMessage,
    required this.lastMessageAt,
    required this.createdAt,
    this.photoUrl,
    this.peternakPhotoUrl,
    this.peternakName,
    this.pakarName,
    this.unreadCount = 0,
    this.lastMessageSenderId,
    this.lastMessageIsRead,
  });

  factory ChatRoomModel.fromJson(Map<String, dynamic> json) =>
      _$ChatRoomModelFromJson(json);

  Map<String, dynamic> toJson() => _$ChatRoomModelToJson(this);

  ChatRoomEntity toEntity() => ChatRoomEntity(
    id: id,
    peternakId: peternakId,
    pakarId: pakarId,
    title: title,
    isAi: isAi,
    isClosed: isClosed,
    lastMessage: lastMessage,
    lastMessageAt: lastMessageAt,
    createdAt: createdAt,
    photoUrl: photoUrl,
    peternakPhotoUrl: peternakPhotoUrl,
    peternakName: peternakName,
    pakarName: pakarName,
    unreadCount: unreadCount,
    lastMessageSenderId: lastMessageSenderId,
    lastMessageIsRead: lastMessageIsRead,
  );
}
