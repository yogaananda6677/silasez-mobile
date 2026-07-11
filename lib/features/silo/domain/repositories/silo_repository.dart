import '../entities/fermentation_cycle_entity.dart';
import '../entities/silo_entity.dart';

/// Kontrak Silo & Fermentasi Repository. Presentation layer hanya
/// bergantung pada abstraksi ini, bukan implementasi Dio secara langsung.
abstract class SiloRepository {
  /// `GET /peternakan/{peternakan_id}/silo`.
  Future<List<SiloEntity>> getSiloList(String peternakanId);

  /// `POST /peternakan/{peternakan_id}/silo`.
  Future<SiloEntity> createSilo({
    required String peternakanId,
    required String nama,
    required int kapasitas,
  });

  /// `DELETE /silo/{silo_id}`.
  Future<void> deleteSilo(String siloId);

  /// `PATCH /silo/{silo_id}`.
  Future<SiloEntity> updateSilo({
    required String siloId,
    String? nama,
    int? kapasitas,
  });

  /// `GET /silo/{silo_id}/fermentasi/aktif`. Null berarti silo itu
  /// sedang tidak punya siklus fermentasi yang berjalan.
  Future<FermentationCycleEntity?> getActiveFermentation(String siloId);

  /// `GET /silo/{silo_id}/fermentasi` — riwayat semua siklus (termasuk
  /// yang sudah selesai/dibatalkan), terbaru duluan.
  Future<List<FermentationCycleEntity>> getFermentationHistory(String siloId);

  /// `POST /silo/{silo_id}/fermentasi/mulai`.
  Future<FermentationCycleEntity> startFermentation({
    required String siloId,
    DateTime? startDate,
    required int plannedDurationDays,
    String? catatan,
  });

  /// `POST /fermentasi/{cycle_id}/selesai`. [status] harus `completed`
  /// atau `cancelled`.
  Future<FermentationCycleEntity> finishFermentation({
    required String cycleId,
    required String status,
    String? catatan,
  });
}
