/// Satu siklus/sesi fermentasi yang berjalan (atau pernah berjalan) di
/// sebuah [SiloEntity]. Ini sumber data "Hari ke-X dari Y", tanggal
/// mulai/selesai, & nama harinya di Dashboard Peternak — sebelumnya semua
/// dummy, sekarang dari `GET/POST /silo/{silo_id}/fermentasi/...`.
class FermentationCycleEntity {
  final String id;
  final String siloId;
  final String siloNama;
  final String? peternakanId;

  final DateTime startDate;
  final DateTime endDate;
  final DateTime? actualEndDate;
  final int plannedDurationDays;

  /// Dihitung backend (lihat `FermentationCycle.current_day` di model),
  /// jadi UI tidak perlu hitung ulang tanggal manual.
  final int currentDay;
  final bool isOverdue;

  /// Nama hari Bahasa Indonesia untuk [startDate]/[endDate], mis. "Senin".
  final String startDayName;
  final String endDayName;

  /// `running` | `completed` | `cancelled`.
  final String status;
  final String? catatan;

  final DateTime createdAt;

  const FermentationCycleEntity({
    required this.id,
    required this.siloId,
    required this.siloNama,
    required this.peternakanId,
    required this.startDate,
    required this.endDate,
    required this.actualEndDate,
    required this.plannedDurationDays,
    required this.currentDay,
    required this.isOverdue,
    required this.startDayName,
    required this.endDayName,
    required this.status,
    required this.catatan,
    required this.createdAt,
  });

  bool get isRunning => status == 'running';
}
