import 'dart:convert';

import '../../../../core/storage/secure_storage_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final SecureStorageService _secureStorageService;

  AuthRepositoryImpl(this._remoteDataSource, this._secureStorageService);

  @override
  Future<UserEntity> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    final result = await _remoteDataSource.login(
      email: email,
      password: password,
      rememberMe: rememberMe,
    );

    // Simpan token & data user untuk auto-login di sesi berikutnya.
    await _secureStorageService.saveAccessToken(result.accessToken);
    await _secureStorageService.saveUserJson(jsonEncode(result.user.toJson()));
    await _secureStorageService.saveLoginPreference(
      rememberMe: rememberMe,
      email: email,
    );

    return result.user.toEntity();
  }

  @override
  Future<UserEntity> register({
    required String fullname,
    required String email,
    required String password,
    String? phone,
  }) async {
    final user = await _remoteDataSource.register(
      fullname: fullname,
      email: email,
      password: password,
      phone: phone,
    );

    // Backend hanya mengembalikan data user (bukan token) saat register,
    // jadi user tetap harus login manual setelah ini.
    return user.toEntity();
  }

  @override
  Future<bool> hasActiveSession() {
    return _secureStorageService.hasActiveSession();
  }

  @override
  Future<UserEntity?> getSavedUser() async {
    final userJson = await _secureStorageService.getUserJson();
    if (userJson == null) return null;

    final map = jsonDecode(userJson) as Map<String, dynamic>;
    return UserModel.fromJson(map).toEntity();
  }

  @override
  Future<bool> shouldRememberLogin() {
    return _secureStorageService.shouldRememberLogin();
  }

  @override
  Future<String?> getRememberedEmail() {
    return _secureStorageService.getRememberedEmail();
  }

  @override
  Future<void> logout() {
    return _secureStorageService.clearSession();
  }
}
