import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/silo_entity.dart';

part 'silo_model.g.dart';

/// Representasi response `POST/GET/PATCH /silo` persis seperti bentuk
/// JSON backend (lihat `app/schemas/silo.py` -> `SiloResponse`).
@JsonSerializable()
class SiloModel {
  final String id;

  @JsonKey(name: 'peternakan_id')
  final String peternakanId;

  final String nama;
  final int kapasitas;
  final String status;

  const SiloModel({
    required this.id,
    required this.peternakanId,
    required this.nama,
    required this.kapasitas,
    required this.status,
  });

  factory SiloModel.fromJson(Map<String, dynamic> json) =>
      _$SiloModelFromJson(json);

  Map<String, dynamic> toJson() => _$SiloModelToJson(this);

  SiloEntity toEntity() => SiloEntity(
    id: id,
    peternakanId: peternakanId,
    nama: nama,
    kapasitas: kapasitas,
    status: status,
  );
}
