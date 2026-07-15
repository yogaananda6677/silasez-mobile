import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/sensor_chart_entity.dart';

class LatestSensorReadingModel {
  final double temperature;
  final double waterContent;
  final double ph;
  final double deltaGas;
  final int? fermentationDay;
  final String phase;
  final String? classification;
  final DateTime recordedAt;

  const LatestSensorReadingModel({
    required this.temperature,
    required this.waterContent,
    required this.ph,
    required this.deltaGas,
    required this.fermentationDay,
    required this.phase,
    required this.classification,
    required this.recordedAt,
  });

  factory LatestSensorReadingModel.fromJson(Map<String, dynamic> json) {
    double value(String key) => (json[key] as num).toDouble();
    return LatestSensorReadingModel(
      temperature: value('temperature'),
      waterContent: value('water_content'),
      ph: value('ph'),
      deltaGas: value('delta_gas'),
      fermentationDay: (json['fermentation_day'] as num?)?.toInt(),
      phase: json['phase'] as String? ?? 'monitoring',
      classification: json['classification'] as String?,
      recordedAt: DateTime.parse(json['recorded_at'] as String).toLocal(),
    );
  }
}

class DashboardRemoteDataSource {
  final Dio _dio;

  DashboardRemoteDataSource(this._dio);

  Future<LatestSensorReadingModel?> getLatestSensorReading(
    String siloId,
  ) async {
    try {
      final response = await _dio.get(ApiEndpoints.latestSiloSensor(siloId));
      if (response.data == null) return null;
      return LatestSensorReadingModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (error) {
      throw DioClient.mapDioException(error);
    }
  }

  Future<SensorChartEntity> getSensorChart({
    required String siloId,
    required int dayFrom,
    required int dayTo,
    int? selectedDay,
    String? fermentationCycleId,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.siloSensorChart(siloId),
        queryParameters: {
          'day_from': dayFrom,
          'day_to': dayTo,
          'selected_day': ?selectedDay,
          'fermentation_cycle_id': ?fermentationCycleId,
        },
      );
      return _chartFromJson(response.data as Map<String, dynamic>);
    } on DioException catch (error) {
      throw DioClient.mapDioException(error);
    }
  }

  SensorChartEntity _chartFromJson(Map<String, dynamic> json) {
    double number(Map<String, dynamic> item, String key) =>
        (item[key] as num).toDouble();

    final analysis = json['analysis'] as Map<String, dynamic>;
    return SensorChartEntity(
      siloId: json['silo_id'] as String,
      fermentationCycleId: json['fermentation_cycle_id'] as String,
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      currentDay: (json['current_day'] as num).toInt(),
      dayFrom: (json['day_from'] as num).toInt(),
      dayTo: (json['day_to'] as num).toInt(),
      selectedDay: (json['selected_day'] as num?)?.toInt(),
      timeline: (json['timeline'] as List<dynamic>).map((value) {
        final item = value as Map<String, dynamic>;
        return SensorChartTimelineEntity(
          day: (item['day'] as num).toInt(),
          date: DateTime.parse(item['date'] as String),
          hasData: item['has_data'] as bool,
          readingCount: (item['reading_count'] as num).toInt(),
          selected: item['selected'] as bool,
        );
      }).toList(),
      points: (json['chart'] as List<dynamic>).map((value) {
        final item = value as Map<String, dynamic>;
        return SensorChartPointEntity(
          day: (item['day'] as num).toInt(),
          date: DateTime.parse(item['date'] as String),
          readingCount: (item['reading_count'] as num).toInt(),
          temperatureAvg: number(item, 'temperature_avg'),
          temperatureMin: number(item, 'temperature_min'),
          temperatureMax: number(item, 'temperature_max'),
          waterContentAvg: number(item, 'water_content_avg'),
          waterContentMin: number(item, 'water_content_min'),
          waterContentMax: number(item, 'water_content_max'),
          phAvg: number(item, 'ph_avg'),
          phMin: number(item, 'ph_min'),
          phMax: number(item, 'ph_max'),
          deltaGasAvg: number(item, 'delta_gas_avg'),
          deltaGasMin: number(item, 'delta_gas_min'),
          deltaGasMax: number(item, 'delta_gas_max'),
          classification: item['classification'] as String?,
        );
      }).toList(),
      selectedDayReadings: (json['selected_day_readings'] as List<dynamic>).map(
        (value) {
          final item = value as Map<String, dynamic>;
          return SensorChartReadingEntity(
            id: item['id'] as String,
            sensorName: item['sensor_nama'] as String,
            temperature: number(item, 'temperature'),
            waterContent: number(item, 'water_content'),
            ph: number(item, 'ph'),
            deltaGas: number(item, 'delta_gas'),
            classification: item['classification'] as String?,
            recordedAt: DateTime.parse(item['recorded_at'] as String).toLocal(),
          );
        },
      ).toList(),
      analysis: SensorChartAnalysisEntity(
        status: analysis['status'] as String,
        summary: analysis['ringkasan'] as String,
        suggestions: (analysis['saran'] as List<dynamic>).cast<String>(),
        temperatureTrend: analysis['temperature_trend'] as String,
        waterContentTrend: analysis['water_content_trend'] as String,
        phTrend: analysis['ph_trend'] as String,
        deltaGasTrend: analysis['delta_gas_trend'] as String,
      ),
    );
  }
}
