import '../../../silo/domain/entities/silo_entity.dart';
import 'sensor_reading_entity.dart';

/// Ringkasan sesi fermentasi yang sedang berjalan, ditampilkan di
/// Dashboard Peternak.
///
/// Peternak sekarang bisa punya banyak silo sekaligus. Dashboard ini
/// menyorot SATU silo (yang lagi ada fermentasi berjalan; kalau gak ada,
/// silo pertama) lewat [selectedSiloId]/[siloName] — [allSilos] tetap
/// disertakan supaya UI bisa nampilin pemilih silo kalau peternak
/// punya lebih dari satu.
class FermentationSummaryEntity {
  final String peternakanId;
  final String peternakanName;

  final List<SiloEntity> allSilos;

  /// Null kalau peternak belum punya silo sama sekali (dashboard harus
  /// nampilin CTA "Buat Silo Pertama").
  final String? selectedSiloId;
  final String siloName;

  /// Kalau `false`, [cycleId]/[currentDay]/[totalDay]/tanggal semuanya
  /// tidak relevan — dashboard harus nampilin CTA "Mulai Fermentasi"
  /// alih-alih tracker/progress card.
  final bool hasActiveFermentation;

  final String? cycleId;
  final int currentDay;
  final int totalDay;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? startDayName;
  final String? endDayName;
  final bool isOverdue;

  final String fermentationStatus;
  final bool isLiveMonitoringActive;
  final bool isMonitoringPhase;
  final List<SensorReadingEntity> sensors;

  const FermentationSummaryEntity({
    required this.peternakanId,
    required this.peternakanName,
    required this.allSilos,
    required this.selectedSiloId,
    required this.siloName,
    required this.hasActiveFermentation,
    required this.cycleId,
    required this.currentDay,
    required this.totalDay,
    required this.startDate,
    required this.endDate,
    required this.startDayName,
    required this.endDayName,
    required this.isOverdue,
    required this.fermentationStatus,
    required this.isLiveMonitoringActive,
    required this.isMonitoringPhase,
    required this.sensors,
  });
}
