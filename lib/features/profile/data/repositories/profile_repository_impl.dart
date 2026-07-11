import 'dart:convert';
import 'dart:io';

import '../../../../core/storage/secure_storage_service.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_datasource.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource _remoteDataSource;
  final SecureStorageService _secureStorageService;

  ProfileRepositoryImpl(this._remoteDataSource, this._secureStorageService);

  @override
  Future<UserEntity> getProfile() async {
    final user = await _remoteDataSource.getProfile();
    await _persistUser(user);
    return user.toEntity();
  }

  @override
  Future<UserEntity> updateProfile({
    required String fullname,
    String? phone,
  }) async {
    final user = await _remoteDataSource.updateProfile(
      fullname: fullname,
      phone: phone,
    );
    await _persistUser(user);
    return user.toEntity();
  }

  @override
  Future<UserEntity> uploadPhoto(File photoFile) async {
    final user = await _remoteDataSource.uploadPhoto(photoFile);
    await _persistUser(user);
    return user.toEntity();
  }

  @override
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) {
    return _remoteDataSource.changePassword(
      oldPassword: oldPassword,
      newPassword: newPassword,
    );
  }

  /// Simpan ulang data user terbaru ke secure storage supaya data yang
  /// dipakai auto-login (splash) tetap sinkron dengan hasil edit terakhir.
  Future<void> _persistUser(UserModel user) {
    return _secureStorageService.saveUserJson(jsonEncode(user.toJson()));
  }
}
