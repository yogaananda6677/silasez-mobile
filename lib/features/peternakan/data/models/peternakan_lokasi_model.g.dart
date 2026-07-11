// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'peternakan_lokasi_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PeternakanLokasiModel _$PeternakanLokasiModelFromJson(
  Map<String, dynamic> json,
) => PeternakanLokasiModel(
  id: json['id'] as String,
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
  provinsi: json['provinsi'] as String?,
  kabupaten: json['kabupaten'] as String?,
  kecamatan: json['kecamatan'] as String?,
  desa: json['desa'] as String?,
  alamatLengkap: json['alamat_lengkap'] as String?,
);

Map<String, dynamic> _$PeternakanLokasiModelToJson(
  PeternakanLokasiModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'provinsi': instance.provinsi,
  'kabupaten': instance.kabupaten,
  'kecamatan': instance.kecamatan,
  'desa': instance.desa,
  'alamat_lengkap': instance.alamatLengkap,
};
