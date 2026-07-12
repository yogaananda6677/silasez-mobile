import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/peternakan_entity.dart';
import 'peternakan_lokasi_model.dart';

part 'peternakan_model.g.dart';

/// Representasi response `GET/POST/PATCH /peternakan` persis seperti
/// bentuk JSON backend (nama & alamat di top-level, koordinat +
/// data administratif di dalam object `lokasi`).
@JsonSerializable()
class PeternakanModel {
  final String id;
  final String nama;
  final String alamat;

  @JsonKey(name: 'jenis_ternak')
  final String jenisTernak;
  @JsonKey(name: 'jumlah_ternak')
  final int jumlahTernak;
  @JsonKey(name: 'jenis_pakan')
  final String jenisPakan;

  /// Nullable karena beberapa response API (mis. hasil endpoint lain yang
  /// mungkin belum menyertakan lokasi) sebaiknya tidak membuat parsing
  /// gagal total.
  final PeternakanLokasiModel? lokasi;

  const PeternakanModel({
    required this.id,
    required this.nama,
    required this.alamat,
    required this.jenisTernak,
    required this.jumlahTernak,
    required this.jenisPakan,
    this.lokasi,
  });

  factory PeternakanModel.fromJson(Map<String, dynamic> json) =>
      _$PeternakanModelFromJson(json);

  Map<String, dynamic> toJson() => _$PeternakanModelToJson(this);

  /// Konversi ke domain entity, meratakan field `lokasi` supaya
  /// presentation layer tidak perlu tahu struktur nested JSON backend.
  PeternakanEntity toEntity() {
    return PeternakanEntity(
      id: id,
      nama: nama,
      alamat: alamat,
      jenisTernak: jenisTernak,
      jumlahTernak: jumlahTernak,
      jenisPakan: jenisPakan,
      latitude: lokasi?.latitude ?? 0,
      longitude: lokasi?.longitude ?? 0,
      provinsi: lokasi?.provinsi,
      kabupaten: lokasi?.kabupaten,
      kecamatan: lokasi?.kecamatan,
      desa: lokasi?.desa,
      alamatLengkap: lokasi?.alamatLengkap,
    );
  }
}
