import '../entities/user_entity.dart';

/// Kontrak Auth Repository. Presentation layer (providers/notifier) hanya
/// bergantung pada abstraksi ini, bukan implementasi Dio secara langsung,
/// supaya gampang di-mock saat unit test.
abstract class AuthRepository {
  Future<UserEntity> login({
    required String email,
    required String password,
    required bool rememberMe,
  });

  Future<UserEntity> register({
    required String fullname,
    required String email,
    required String password,
    String? phone,
  });

  /// Cek apakah ada sesi tersimpan (dipakai untuk auto-login di splash).
  Future<bool> hasActiveSession();

  /// Ambil data user yang tersimpan dari sesi sebelumnya (auto-login).
  /// Return null jika tidak ada sesi aktif.
  Future<UserEntity?> getSavedUser();

  Future<bool> shouldRememberLogin();

  Future<String?> getRememberedEmail();

  Future<void> logout();
}
