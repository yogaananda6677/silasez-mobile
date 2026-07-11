import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';

class LatestSensorReadingModel {
  final double temperature;
  final double humidity;
  final double ph;
  final double methane;
  final double ammonia;
  final double co2;
  final DateTime recordedAt;

  const LatestSensorReadingModel({
    required this.temperature,
    required this.humidity,
    required this.ph,
    required this.methane,
    required this.ammonia,
    required this.co2,
    required this.recordedAt,
  });

  factory LatestSensorReadingModel.fromJson(Map<String, dynamic> json) {
    double value(String key) => (json[key] as num).toDouble();
    return LatestSensorReadingModel(
      temperature: value('temperature'),
      humidity: value('humidity'),
      ph: value('ph'),
      methane: value('methane'),
      ammonia: value('ammonia'),
      co2: value('co2'),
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
