import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/peternakan_model.dart';

/// Layer paling bawah yang benar-benar memanggil REST API `/peternakan`
/// lewat Dio. Tidak ada business logic di sini, murni request/response
/// mapping.
class PeternakanRemoteDataSource {
  final Dio _dio;

  PeternakanRemoteDataSource(this._dio);

  Future<List<PeternakanModel>> getList() async {
    try {
      final response = await _dio.get(ApiEndpoints.peternakan);
      final list = response.data as List<dynamic>;
      return list
          .map((json) => PeternakanModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  Future<PeternakanModel> getDetail(String id) async {
    try {
      final response = await _dio.get(ApiEndpoints.peternakanDetail(id));
      return PeternakanModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  Future<PeternakanModel> create({
    required String nama,
    required String alamat,
    required String jenisTernak,
    required int jumlahTernak,
    required String jenisPakan,
    required double latitude,
    required double longitude,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.peternakan,
        data: {
          'nama': nama,
          'alamat': alamat,
          'jenis_ternak': jenisTernak,
          'jumlah_ternak': jumlahTernak,
          'jenis_pakan': jenisPakan,
          'latitude': latitude,
          'longitude': longitude,
        },
      );
      return PeternakanModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  Future<PeternakanModel> update({
    required String id,
    required String nama,
    required String alamat,
    required String jenisTernak,
    required int jumlahTernak,
    required String jenisPakan,
    required double latitude,
    required double longitude,
  }) async {
    try {
      final response = await _dio.patch(
        ApiEndpoints.peternakanDetail(id),
        data: {
          'nama': nama,
          'alamat': alamat,
          'jenis_ternak': jenisTernak,
          'jumlah_ternak': jumlahTernak,
          'jenis_pakan': jenisPakan,
          'latitude': latitude,
          'longitude': longitude,
        },
      );
      return PeternakanModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  Future<void> delete(String id) async {
    try {
      await _dio.delete(ApiEndpoints.peternakanDetail(id));
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }
}
