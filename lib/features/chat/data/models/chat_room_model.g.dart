// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_room_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChatRoomModel _$ChatRoomModelFromJson(Map<String, dynamic> json) =>
    ChatRoomModel(
      id: json['id'] as String,
      peternakId: json['peternak_id'] as String,
      pakarId: json['pakar_id'] as String?,
      title: json['title'] as String?,
      isAi: json['is_ai'] as bool,
      isClosed: json['is_closed'] as bool,
      lastMessage: json['last_message'] as String?,
      lastMessageAt: json['last_message_at'] == null
          ? null
          : DateTime.parse(json['last_message_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      photoUrl: json['pakar_photo_url'] as String?,
    );

Map<String, dynamic> _$ChatRoomModelToJson(ChatRoomModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'peternak_id': instance.peternakId,
      'pakar_id': instance.pakarId,
      'title': instance.title,
      'is_ai': instance.isAi,
      'is_closed': instance.isClosed,
      'last_message': instance.lastMessage,
      'last_message_at': instance.lastMessageAt?.toIso8601String(),
      'created_at': instance.createdAt.toIso8601String(),
      'pakar_photo_url': instance.photoUrl,
    };