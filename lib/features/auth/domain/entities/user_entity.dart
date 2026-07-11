/// Entity domain untuk User, dipakai di seluruh presentation layer.
///
/// Terpisah dari [UserModel] (data layer) supaya perubahan struktur
/// response API tidak langsung merembet ke UI.
class UserEntity {
  final String id;
  final String fullname;
  final String email;
  final String? phone;
  final String role;
  final String? photoUrl;

  /// Hanya terisi dari response Profile (`GET/PATCH /users/me`), karena
  /// endpoint Login/Register backend tidak mengembalikan field ini.
  /// Null berarti belum diketahui (bukan berarti nonaktif).
  final bool? isActive;

  const UserEntity({
    required this.id,
    required this.fullname,
    required this.email,
    required this.phone,
    required this.role,
    this.photoUrl,
    this.isActive,
  });

  /// Helper untuk membuat salinan entity dengan sebagian field diubah.
  /// Dipakai oleh fitur Profile (Edit Profile & Upload Foto) supaya
  /// tidak perlu bikin instance baru manual field-by-field.
  UserEntity copyWith({
    String? fullname,
    String? phone,
    String? photoUrl,
    bool? isActive,
  }) {
    return UserEntity(
      id: id,
      fullname: fullname ?? this.fullname,
      email: email,
      phone: phone ?? this.phone,
      role: role,
      photoUrl: photoUrl ?? this.photoUrl,
      isActive: isActive ?? this.isActive,
    );
  }
}
