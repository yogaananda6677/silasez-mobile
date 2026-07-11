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
  );
}