import 'dart:io';

import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../auth/data/models/user_model.dart';

/// Layer paling bawah untuk fitur Profile, murni request/response mapping
/// lewat Dio. Tidak ada business logic (penyimpanan sesi, dsb) di sini,
/// itu tanggung jawab [ProfileRepositoryImpl].
class ProfileRemoteDataSource {
  final Dio _dio;

  ProfileRemoteDataSource(this._dio);

  Future<UserModel> getProfile() async {
    try {
      final response = await _dio.get(ApiEndpoints.profile);
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  /// Backend: `PATCH /users/me` (lihat `app/api/users.py`), hanya field
  /// yang dikirim yang akan diupdate (`exclude_unset=True` di service).
  Future<UserModel> updateProfile({
    required String fullname,
    String? phone,
  }) async {
    try {
      final response = await _dio.patch(
        ApiEndpoints.profile,
        data: {
          'fullname': fullname,
          if (phone != null) 'phone': phone,
        },
      );
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  Future<UserModel> uploadPhoto(File photoFile) async {
    try {
      final formData = FormData.fromMap({
        // Backend membaca ekstensi dari `file.filename` untuk validasi
        // format (lihat `user_service.py`), jadi filename wajib disertakan.
        'file': await MultipartFile.fromFile(
          photoFile.path,
          filename: photoFile.path.split(Platform.pathSeparator).last,
        ),
      });
      final response = await _dio.post(
        ApiEndpoints.profilePhoto,
        data: formData,
      );
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  /// Backend: `POST /users/me/change-password` (bukan PUT), lihat
  /// `app/api/users.py`.
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      await _dio.post(
        ApiEndpoints.changePassword,
        data: {
          'old_password': oldPassword,
          'new_password': newPassword,
        },
      );
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }
}
