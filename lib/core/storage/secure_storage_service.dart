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
  static const _keyRememberLogin = 'remember_login';
  static const _keyRememberedEmail = 'remembered_email';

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

  Future<void> saveLoginPreference({
    required bool rememberMe,
    required String email,
  }) async {
    await _storage.write(key: _keyRememberLogin, value: rememberMe.toString());
    if (rememberMe) {
      await _storage.write(key: _keyRememberedEmail, value: email);
    } else {
      await _storage.delete(key: _keyRememberedEmail);
    }
  }

  Future<bool> shouldRememberLogin() async {
    // Sesi versi aplikasi lama tetap dianggap aktif agar pengguna tidak
    // tiba-tiba logout setelah melakukan pembaruan aplikasi.
    return await _storage.read(key: _keyRememberLogin) != 'false';
  }

  Future<String?> getRememberedEmail() {
    return _storage.read(key: _keyRememberedEmail);
  }

  /// Dipanggil saat logout, membersihkan seluruh sesi tersimpan.
  Future<void> clearSession() async {
    await _storage.delete(key: _keyAccessToken);
    await _storage.delete(key: _keyUserJson);
  }

  Future<bool> hasActiveSession() async {
    if (!await shouldRememberLogin()) {
      await clearSession();
      return false;
    }
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }
}
