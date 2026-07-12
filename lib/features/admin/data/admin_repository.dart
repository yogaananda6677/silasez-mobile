import 'package:dio/dio.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../domain/entities/admin_overview_entity.dart';

class AdminRepository {
  final Dio _dio;

  AdminRepository(this._dio);

  Future<AdminOverviewEntity> getOverview() async {
    try {
      final response = await _dio.get(ApiEndpoints.adminOverview);
      final json = response.data as Map<String, dynamic>;
      return AdminOverviewEntity(
        totalUsers: json['total_users'] as int,
        totalFarms: json['total_peternakan'] as int,
        totalSilos: json['total_silos'] as int,
        activeCycles: json['active_cycles'] as int,
        pendingDevices: json['pending_devices'] as int,
        farms: (json['peternakan'] as List<dynamic>)
            .map((item) => _farmFromJson(item as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (error) {
      throw DioClient.mapDioException(error);
    }
  }

  Future<List<PendingDeviceEntity>> getPendingDevices() async {
    try {
      final response = await _dio.get(ApiEndpoints.adminPendingDevices);
      return (response.data as List<dynamic>)
          .map((item) => _deviceFromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (error) {
      throw DioClient.mapDioException(error);
    }
  }

  Future<void> createPakar({
    required String fullname,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      await _dio.post(
        ApiEndpoints.adminPakar,
        data: {
          'fullname': fullname,
          'email': email,
          'phone': phone,
          'password': password,
        },
      );
    } on DioException catch (error) {
      throw DioClient.mapDioException(error);
    }
  }

  Future<void> approveDevice({
    required String deviceId,
    required String siloId,
    required String name,
    required String type,
  }) async {
    try {
      await _dio.post(
        ApiEndpoints.adminApproveDevice(deviceId),
        data: {'silo_id': siloId, 'nama': name, 'tipe': type},
      );
    } on DioException catch (error) {
      throw DioClient.mapDioException(error);
    }
  }

  AdminFarmEntity _farmFromJson(Map<String, dynamic> json) {
    return AdminFarmEntity(
      id: json['id'] as String,
      name: json['nama'] as String,
      address: json['alamat'] as String?,
      livestockType: json['jenis_ternak'] as String,
      livestockCount: json['jumlah_ternak'] as int,
      feedType: json['jenis_pakan'] as String,
      ownerName: json['owner_name'] as String,
      ownerEmail: json['owner_email'] as String,
      silos: (json['silos'] as List<dynamic>)
          .map((item) => _siloFromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  AdminSiloEntity _siloFromJson(Map<String, dynamic> json) {
    return AdminSiloEntity(
      id: json['id'] as String,
      name: json['nama'] as String,
      capacity: json['kapasitas'] as int,
      status: json['status'] as String,
      sensorCount: json['sensor_count'] as int,
      activeCycleCount: json['active_cycle_count'] as int,
    );
  }

  PendingDeviceEntity _deviceFromJson(Map<String, dynamic> json) {
    return PendingDeviceEntity(
      id: json['id'] as String,
      deviceId: json['device_id'] as String,
      name: json['nama'] as String,
      type: json['tipe'] as String,
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
    );
  }
}
