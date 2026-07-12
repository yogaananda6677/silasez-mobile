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
      peternakPhotoUrl: json['peternak_photo_url'] as String?,
      peternakName: json['peternak_name'] as String?,
      pakarName: json['pakar_name'] as String?,
      unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
      lastMessageSenderId: json['last_message_sender_id'] as String?,
      lastMessageIsRead: json['last_message_is_read'] as bool?,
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
      'peternak_photo_url': instance.peternakPhotoUrl,
      'peternak_name': instance.peternakName,
      'pakar_name': instance.pakarName,
      'unread_count': instance.unreadCount,
      'last_message_sender_id': instance.lastMessageSenderId,
      'last_message_is_read': instance.lastMessageIsRead,
    };
