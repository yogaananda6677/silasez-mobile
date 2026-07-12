import 'package:dio/dio.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../silo/data/models/fermentation_cycle_model.dart';
import '../domain/entities/history_entity.dart';

class HistoryRepository {
  final Dio _dio;

  HistoryRepository(this._dio);

  Future<FermentationHistoryEntity> getFirstAccessibleHistory({
    required bool isPakar,
  }) async {
    try {
      final farmsResponse = await _dio.get(
        isPakar ? ApiEndpoints.pakarPeternakan : ApiEndpoints.peternakan,
      );
      final farms = farmsResponse.data as List<dynamic>;
      if (farms.isEmpty) {
        return const FermentationHistoryEntity(
          peternakanId: '',
          sensorLogs: [],
          cycles: [],
        );
      }
      final firstFarm = farms.first as Map<String, dynamic>;
      return getHistory(firstFarm['id'] as String);
    } on DioException catch (error) {
      throw DioClient.mapDioException(error);
    }
  }

  Future<FermentationHistoryEntity> getHistory(String peternakanId) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.peternakanHistory(peternakanId),
        queryParameters: const {'sensor_limit': 500, 'fermentation_limit': 200},
      );
      final json = response.data as Map<String, dynamic>;
      final logs =
          (json['sensor_logs'] as List<dynamic>? ?? const [])
              .map((item) => _readingFromJson(item as Map<String, dynamic>))
              .toList()
            ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
      final cycles =
          (json['fermentation_cycles'] as List<dynamic>? ?? const [])
              .map(
                (item) => FermentationCycleModel.fromJson(
                  item as Map<String, dynamic>,
                ).toEntity(),
              )
              .toList()
            ..sort((a, b) => b.startDate.compareTo(a.startDate));
      return FermentationHistoryEntity(
        peternakanId: json['peternakan_id'] as String,
        sensorLogs: logs,
        cycles: cycles,
      );
    } on DioException catch (error) {
      throw DioClient.mapDioException(error);
    }
  }

  SensorHistoryEntity _readingFromJson(Map<String, dynamic> json) {
    double number(String key) => (json[key] as num?)?.toDouble() ?? 0;
    return SensorHistoryEntity(
      id: json['id'] as String,
      siloId: json['silo_id'] as String,
      siloName: json['silo_nama'] as String? ?? '-',
      temperature: number('temperature'),
      waterContent: number('water_content'),
      ph: number('ph'),
      deltaGas: number('delta_gas'),
      fermentationDay: (json['fermentation_day'] as num?)?.toInt(),
      phase: json['phase'] as String? ?? 'monitoring',
      classification: json['classification'] as String?,
      recordedAt: DateTime.parse(json['recorded_at'] as String).toLocal(),
    );
  }
}
