// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pakar_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PakarModel _$PakarModelFromJson(Map<String, dynamic> json) => PakarModel(
  id: json['id'] as String,
  fullname: json['fullname'] as String,
  email: json['email'] as String,
  phone: json['phone'] as String?,
  photoUrl: json['photo_url'] as String?,
);

Map<String, dynamic> _$PakarModelToJson(PakarModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'fullname': instance.fullname,
      'email': instance.email,
      'phone': instance.phone,
      'photo_url': instance.photoUrl,
    };
