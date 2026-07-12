import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';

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
}
