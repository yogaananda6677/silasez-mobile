import 'dart:io';

import '../../../auth/domain/entities/user_entity.dart';

/// Kontrak Profile Repository.
///
/// Sengaja TIDAK membuat entity baru (mis. `ProfileEntity`) karena data
/// profil adalah data user yang sama persis dengan yang dipakai fitur Auth
/// ([UserEntity]) — hanya field `photoUrl` yang relevan tambahan di sini.
/// Reuse ini menghindari duplicate model sesuai aturan CLAUDE.md.
abstract class ProfileRepository {
  /// Ambil data profil user yang sedang login dari server (`GET /users/me`).
  Future<UserEntity> getProfile();

  /// Update fullname & phone user (`PUT /users/me`).
  Future<UserEntity> updateProfile({
    required String fullname,
    String? phone,
  });

  /// Upload/ganti foto profil user (`POST /users/me/photo`, multipart).
  Future<UserEntity> uploadPhoto(File photoFile);

  /// Ganti password user (`POST /users/me/change-password`).
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  });
}
