import 'package:json_annotation/json_annotation.dart';

part 'peternakan_lokasi_model.g.dart';

/// Representasi object `lokasi` (nested) di response `GET/POST/PATCH
/// /peternakan`. Berisi koordinat + hasil reverse-geocoding administratif
/// dari backend (provinsi/kabupaten/kecamatan/desa/alamat_lengkap).
@JsonSerializable()
class PeternakanLokasiModel {
  final String id;
  final double latitude;
  final double longitude;
  final String? provinsi;
  final String? kabupaten;
  final String? kecamatan;
  final String? desa;

  @JsonKey(name: 'alamat_lengkap')
  final String? alamatLengkap;

  const PeternakanLokasiModel({
    required this.id,
    required this.latitude,
    required this.longitude,
    this.provinsi,
    this.kabupaten,
    this.kecamatan,
    this.desa,
    this.alamatLengkap,
  });

  factory PeternakanLokasiModel.fromJson(Map<String, dynamic> json) =>
      _$PeternakanLokasiModelFromJson(json);

  Map<String, dynamic> toJson() => _$PeternakanLokasiModelToJson(this);
}
