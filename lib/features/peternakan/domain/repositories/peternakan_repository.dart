import '../entities/peternakan_entity.dart';

/// Kontrak Peternakan Repository. Presentation layer (providers/notifier)
/// hanya bergantung pada abstraksi ini, bukan implementasi Dio secara
/// langsung, supaya gampang di-mock saat unit test.
abstract class PeternakanRepository {
  /// `GET /peternakan` — daftar peternakan milik user yang sedang login.
  /// Dipakai juga untuk gating: list kosong berarti user wajib mengisi
  /// data peternakan dulu sebelum bisa membuka Dashboard.
  Future<List<PeternakanEntity>> getPeternakanList();

  /// `GET /peternakan/{id}`.
  Future<PeternakanEntity> getPeternakanDetail(String id);

  /// `POST /peternakan`.
  Future<PeternakanEntity> createPeternakan({
    required String nama,
    required String alamat,
    required String jenisTernak,
    required int jumlahTernak,
    required String jenisPakan,
    required double latitude,
    required double longitude,
  });

  /// `PATCH /peternakan/{id}`.
  Future<PeternakanEntity> updatePeternakan({
    required String id,
    required String nama,
    required String alamat,
    required String jenisTernak,
    required int jumlahTernak,
    required String jenisPakan,
    required double latitude,
    required double longitude,
  });

  /// `DELETE /peternakan/{id}`.
  Future<void> deletePeternakan(String id);
}
