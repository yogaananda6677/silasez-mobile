class SensorChartTimelineEntity {
  final int day;
  final DateTime date;
  final bool hasData;
  final int readingCount;
  final bool selected;

  const SensorChartTimelineEntity({
    required this.day,
    required this.date,
    required this.hasData,
    required this.readingCount,
    required this.selected,
  });
}

class SensorChartPointEntity {
  final int day;
  final DateTime date;
  final int readingCount;
  final double temperatureAvg;
  final double temperatureMin;
  final double temperatureMax;
  final double waterContentAvg;
  final double waterContentMin;
  final double waterContentMax;
  final double phAvg;
  final double phMin;
  final double phMax;
  final double deltaGasAvg;
  final double deltaGasMin;
  final double deltaGasMax;
  final String? classification;

  const SensorChartPointEntity({
    required this.day,
    required this.date,
    required this.readingCount,
    required this.temperatureAvg,
    required this.temperatureMin,
    required this.temperatureMax,
    required this.waterContentAvg,
    required this.waterContentMin,
    required this.waterContentMax,
    required this.phAvg,
    required this.phMin,
    required this.phMax,
    required this.deltaGasAvg,
    required this.deltaGasMin,
    required this.deltaGasMax,
    required this.classification,
  });
}

class SensorChartReadingEntity {
  final String id;
  final String sensorName;
  final double temperature;
  final double waterContent;
  final double ph;
  final double deltaGas;
  final String? classification;
  final DateTime recordedAt;

  const SensorChartReadingEntity({
    required this.id,
    required this.sensorName,
    required this.temperature,
    required this.waterContent,
    required this.ph,
    required this.deltaGas,
    required this.classification,
    required this.recordedAt,
  });
}

class SensorChartAnalysisEntity {
  final String status;
  final String summary;
  final List<String> suggestions;
  final String temperatureTrend;
  final String waterContentTrend;
  final String phTrend;
  final String deltaGasTrend;

  const SensorChartAnalysisEntity({
    required this.status,
    required this.summary,
    required this.suggestions,
    required this.temperatureTrend,
    required this.waterContentTrend,
    required this.phTrend,
    required this.deltaGasTrend,
  });
}

class SensorChartEntity {
  final String siloId;
  final String fermentationCycleId;
  final DateTime startDate;
  final DateTime endDate;
  final int currentDay;
  final int dayFrom;
  final int dayTo;
  final int? selectedDay;
  final List<SensorChartTimelineEntity> timeline;
  final List<SensorChartPointEntity> points;
  final List<SensorChartReadingEntity> selectedDayReadings;
  final SensorChartAnalysisEntity analysis;

  const SensorChartEntity({
    required this.siloId,
    required this.fermentationCycleId,
    required this.startDate,
    required this.endDate,
    required this.currentDay,
    required this.dayFrom,
    required this.dayTo,
    required this.selectedDay,
    required this.timeline,
    required this.points,
    required this.selectedDayReadings,
    required this.analysis,
  });
}
