import '../../../silo/domain/entities/fermentation_cycle_entity.dart';

class SensorHistoryEntity {
  final String id;
  final String siloId;
  final String siloName;
  final double temperature;
  final double waterContent;
  final double ph;
  final double deltaGas;
  final int? fermentationDay;
  final String phase;
  final String? classification;
  final DateTime recordedAt;

  const SensorHistoryEntity({
    required this.id,
    required this.siloId,
    required this.siloName,
    required this.temperature,
    required this.waterContent,
    required this.ph,
    required this.deltaGas,
    required this.fermentationDay,
    required this.phase,
    required this.classification,
    required this.recordedAt,
  });
}

class FermentationHistoryEntity {
  final String peternakanId;
  final List<SensorHistoryEntity> sensorLogs;
  final List<FermentationCycleEntity> cycles;

  const FermentationHistoryEntity({
    required this.peternakanId,
    required this.sensorLogs,
    required this.cycles,
  });

  List<SensorHistoryEntity> readingsFor(FermentationCycleEntity cycle) {
    final end =
        cycle.actualEndDate ??
        (cycle.isRunning
            ? DateTime.now()
            : cycle.endDate.add(const Duration(days: 1)));
    return sensorLogs.where((item) {
      return item.siloId == cycle.siloId &&
          !item.recordedAt.isBefore(cycle.startDate) &&
          !item.recordedAt.isAfter(end);
    }).toList();
  }
}
