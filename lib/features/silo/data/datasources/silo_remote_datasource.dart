import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/fermentation_cycle_model.dart';
import '../models/silo_model.dart';

/// Layer paling bawah yang benar-benar memanggil REST API `/silo` &
/// `/fermentasi` lewat Dio. Tidak ada business logic di sini, murni
/// request/response mapping (sama pola dengan `PeternakanRemoteDataSource`
/// & `ChatRemoteDataSource`).
class SiloRemoteDataSource {
  final Dio _dio;

  SiloRemoteDataSource(this._dio);

  Future<List<SiloModel>> getSiloList(String peternakanId) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.silosByPeternakan(peternakanId),
      );
      final list = response.data as List<dynamic>;
      return list
          .map((json) => SiloModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  Future<SiloModel> createSilo({
    required String peternakanId,
    required String nama,
    required int kapasitas,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.silosByPeternakan(peternakanId),
        data: {'nama': nama, 'kapasitas': kapasitas},
      );
      return SiloModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  Future<void> deleteSilo(String siloId) async {
    try {
      await _dio.delete(ApiEndpoints.siloDetail(siloId));
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  Future<SiloModel> updateSilo({
    required String siloId,
    String? nama,
    int? kapasitas,
  }) async {
    try {
      final response = await _dio.patch(
        ApiEndpoints.siloDetail(siloId),
        data: {
          if (nama != null) 'nama': nama,
          if (kapasitas != null) 'kapasitas': kapasitas,
        },
      );
      return SiloModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  /// Backend mengembalikan `null` (body kosong `null`, HTTP 200) kalau
  /// silo ini gak punya siklus yang lagi `running` — bukan 404, lihat
  /// `FermentationService.get_active` & `response_model=Optional[...]`
  /// di `app/api/fermentasi.py`.
  Future<FermentationCycleModel?> getActiveFermentation(String siloId) async {
    try {
      final response = await _dio.get(ApiEndpoints.fermentasiAktif(siloId));
      if (response.data == null) return null;
      return FermentationCycleModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  Future<List<FermentationCycleModel>> getFermentationHistory(
    String siloId,
  ) async {
    try {
      final response = await _dio.get(ApiEndpoints.fermentasiHistory(siloId));
      final list = response.data as List<dynamic>;
      return list
          .map(
            (json) =>
                FermentationCycleModel.fromJson(json as Map<String, dynamic>),
          )
          .toList();
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  Future<FermentationCycleModel> startFermentation({
    required String siloId,
    DateTime? startDate,
    required int plannedDurationDays,
    String? catatan,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.fermentasiMulai(siloId),
        data: {
          if (startDate != null) 'start_date': _formatDate(startDate),
          'planned_duration_days': plannedDurationDays,
          if (catatan != null && catatan.isNotEmpty) 'catatan': catatan,
        },
      );
      return FermentationCycleModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  Future<FermentationCycleModel> finishFermentation({
    required String cycleId,
    required String status,
    String? catatan,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.fermentasiSelesai(cycleId),
        data: {
          'status': status,
          if (catatan != null && catatan.isNotEmpty) 'catatan': catatan,
        },
      );
      return FermentationCycleModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  /// Backend mengharapkan tanggal murni `YYYY-MM-DD` (Pydantic `date`,
  /// bukan `datetime`) — kirim jam/menit/timezone bakal ditolak 422.
  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
