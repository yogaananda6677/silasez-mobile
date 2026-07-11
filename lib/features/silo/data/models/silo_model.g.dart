// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'silo_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SiloModel _$SiloModelFromJson(Map<String, dynamic> json) => SiloModel(
  id: json['id'] as String,
  peternakanId: json['peternakan_id'] as String,
  nama: json['nama'] as String,
  kapasitas: (json['kapasitas'] as num).toInt(),
  status: json['status'] as String,
);

Map<String, dynamic> _$SiloModelToJson(SiloModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'peternakan_id': instance.peternakanId,
      'nama': instance.nama,
      'kapasitas': instance.kapasitas,
      'status': instance.status,
    };
