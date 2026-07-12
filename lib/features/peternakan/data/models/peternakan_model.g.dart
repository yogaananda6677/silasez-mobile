// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'peternakan_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PeternakanModel _$PeternakanModelFromJson(Map<String, dynamic> json) =>
    PeternakanModel(
      id: json['id'] as String,
      nama: json['nama'] as String,
      alamat: json['alamat'] as String,
      jenisTernak: json['jenis_ternak'] as String,
      jumlahTernak: (json['jumlah_ternak'] as num).toInt(),
      jenisPakan: json['jenis_pakan'] as String,
      lokasi: json['lokasi'] == null
          ? null
          : PeternakanLokasiModel.fromJson(
              json['lokasi'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$PeternakanModelToJson(PeternakanModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'nama': instance.nama,
      'alamat': instance.alamat,
      'jenis_ternak': instance.jenisTernak,
      'jumlah_ternak': instance.jumlahTernak,
      'jenis_pakan': instance.jenisPakan,
      'lokasi': instance.lokasi,
    };
