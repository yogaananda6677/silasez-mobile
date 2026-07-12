/// Entity domain untuk Peternakan, dipakai di seluruh presentation layer.
///
/// Data lokasi (`lokasi` di response backend) sengaja diratakan (flatten)
/// ke sini, bukan dibuat entity terpisah, karena dari sisi UI Peternakan
/// & lokasinya selalu ditampilkan/diedit sebagai satu kesatuan (nama,
/// alamat, titik koordinat di peta).
class PeternakanEntity {
  final String id;
  final String nama;
  final String alamat;

  /// Data ternak. Wajib diisi di backend (required saat create), jadi
  /// tidak nullable di sini juga.
  final String jenisTernak;
  final int jumlahTernak;
  final String jenisPakan;

  final double latitude;
  final double longitude;

  /// Field administratif (provinsi/kabupaten/kecamatan/desa) & alamat
  /// lengkap hasil reverse-geocoding backend. Hanya terisi dari response
  /// GET/PATCH, TIDAK dikirim saat create (backend yang menghitungnya).
  final String? provinsi;
  final String? kabupaten;
  final String? kecamatan;
  final String? desa;
  final String? alamatLengkap;

  const PeternakanEntity({
    required this.id,
    required this.nama,
    required this.alamat,
    required this.jenisTernak,
    required this.jumlahTernak,
    required this.jenisPakan,
    required this.latitude,
    required this.longitude,
    this.provinsi,
    this.kabupaten,
    this.kecamatan,
    this.desa,
    this.alamatLengkap,
  });

  PeternakanEntity copyWith({
    String? nama,
    String? alamat,
    String? jenisTernak,
    int? jumlahTernak,
    String? jenisPakan,
    double? latitude,
    double? longitude,
  }) {
    return PeternakanEntity(
      id: id,
      nama: nama ?? this.nama,
      alamat: alamat ?? this.alamat,
      jenisTernak: jenisTernak ?? this.jenisTernak,
      jumlahTernak: jumlahTernak ?? this.jumlahTernak,
      jenisPakan: jenisPakan ?? this.jenisPakan,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      provinsi: provinsi,
      kabupaten: kabupaten,
      kecamatan: kecamatan,
      desa: desa,
      alamatLengkap: alamatLengkap,
    );
  }
}
