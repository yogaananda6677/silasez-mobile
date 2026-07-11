import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Wrapper flutter_secure_storage khusus untuk menyimpan credential
/// sensitif (access token, data user ringkas untuk auto-login).
///
/// Dipisah jadi service sendiri (bukan dipanggil langsung di repository)
/// supaya storage bisa diganti/di-mock dengan mudah saat testing.
class SecureStorageService {
  final FlutterSecureStorage _storage;

  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _keyAccessToken = 'access_token';
  static const _keyUserJson = 'user_json';

  Future<void> saveAccessToken(String token) {
    return _storage.write(key: _keyAccessToken, value: token);
  }

  Future<String?> getAccessToken() {
    return _storage.read(key: _keyAccessToken);
  }

  Future<void> saveUserJson(String userJson) {
    return _storage.write(key: _keyUserJson, value: userJson);
  }

  Future<String?> getUserJson() {
    return _storage.read(key: _keyUserJson);
  }

  /// Dipanggil saat logout, membersihkan seluruh sesi tersimpan.
  Future<void> clearSession() async {
    await _storage.delete(key: _keyAccessToken);
    await _storage.delete(key: _keyUserJson);
  }

  Future<bool> hasActiveSession() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }
}
