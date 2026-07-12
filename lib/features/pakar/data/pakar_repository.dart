import 'package:dio/dio.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../history/domain/entities/history_entity.dart';
import '../../silo/data/models/fermentation_cycle_model.dart';
import '../domain/entities/pakar_monitoring_entity.dart';

class PakarRepository {
  final Dio _dio;

  PakarRepository(this._dio);

  Future<List<PakarFarmSummaryEntity>> getFarms() async {
    try {
      final response = await _dio.get(ApiEndpoints.pakarPeternakan);
      return (response.data as List<dynamic>)
          .map((item) => _farmFromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (error) {
      throw DioClient.mapDioException(error);
    }
  }

  Future<PakarFarmDetailEntity> getFarmDetail(String farmId) async {
    try {
      final response = await _dio.get(
        '${ApiEndpoints.pakarPeternakan}/$farmId',
      );
      final json = response.data as Map<String, dynamic>;
      return PakarFarmDetailEntity(
        farm: _farmFromJson(json),
        silos: (json['silos'] as List<dynamic>)
            .map((item) => _siloFromJson(item as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (error) {
      throw DioClient.mapDioException(error);
    }
  }

  Future<FermentationHistoryEntity> getFarmHistory(String farmId) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.peternakanHistory(farmId),
        queryParameters: const {'sensor_limit': 500, 'fermentation_limit': 200},
      );
      final json = response.data as Map<String, dynamic>;
      final logs =
          (json['sensor_logs'] as List<dynamic>)
              .map((item) => _historyReading(item as Map<String, dynamic>))
              .toList()
            ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
      final cycles = (json['fermentation_cycles'] as List<dynamic>)
          .map(
            (item) => FermentationCycleModel.fromJson(
              item as Map<String, dynamic>,
            ).toEntity(),
          )
          .toList();
      return FermentationHistoryEntity(
        peternakanId: farmId,
        sensorLogs: logs,
        cycles: cycles,
      );
    } on DioException catch (error) {
      throw DioClient.mapDioException(error);
    }
  }

  PakarFarmSummaryEntity _farmFromJson(Map<String, dynamic> json) {
    final owner = json['owner'] as Map<String, dynamic>;
    return PakarFarmSummaryEntity(
      id: json['id'] as String,
      name: json['nama'] as String,
      address: json['alamat'] as String?,
      ownerId: owner['id'] as String,
      ownerName: owner['fullname'] as String,
      livestockType: json['jenis_ternak'] as String,
      livestockCount: json['jumlah_ternak'] as int,
      siloCount: json['jumlah_silo'] as int,
      condition: json['kondisi'] as String,
      chatRoomId: json['chat_room_id'] as String,
      latestReading: _readingFromJson(json['pembacaan_terbaru']),
    );
  }

  PakarSiloEntity _siloFromJson(Map<String, dynamic> json) {
    return PakarSiloEntity(
      id: json['id'] as String,
      name: json['nama'] as String,
      capacity: json['kapasitas'] as int,
      status: json['status'] as String,
      condition: json['kondisi'] as String,
      latestReading: _readingFromJson(json['pembacaan_terbaru']),
    );
  }

  PakarReadingEntity? _readingFromJson(dynamic value) {
    if (value == null) return null;
    final json = value as Map<String, dynamic>;
    double number(String key) => (json[key] as num).toDouble();
    return PakarReadingEntity(
      temperature: number('temperature'),
      waterContent: number('water_content'),
      ph: number('ph'),
      deltaGas: number('delta_gas'),
      recordedAt: DateTime.parse(json['recorded_at'] as String).toLocal(),
    );
  }

  SensorHistoryEntity _historyReading(Map<String, dynamic> json) {
    double number(String key) => (json[key] as num).toDouble();
    return SensorHistoryEntity(
      id: json['id'] as String,
      siloId: json['silo_id'] as String,
      siloName: json['silo_nama'] as String,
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
