import '../entities/admin_summary_entity.dart';
import '../entities/fermentation_summary_entity.dart';

/// Kontrak Dashboard Repository. Presentation layer hanya bergantung pada
/// abstraksi ini, bukan implementasi Dio/dummy secara langsung.
abstract class DashboardRepository {
  /// Dashboard untuk role `peternak` / `pakar`.
  Future<FermentationSummaryEntity> getFermentationSummary();

  /// Dashboard untuk role `admin`.
  Future<AdminSummaryEntity> getAdminSummary();
}
