import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/user_entity.dart';

part "user_model.g.dart";

/// Representasi data user persis seperti response backend
/// (`UserResponse` di `app/schemas/auth.py` untuk Login/Register,
/// `UserProfileResponse` di `app/schemas/user.py` untuk Profile —
/// keduanya di-share lewat model ini, field yang tidak ada di salah
/// satu response akan otomatis null).
@JsonSerializable()
class UserModel {
  final String id;
  final String fullname;
  final String email;
  final String? phone;
  final String role;

  @JsonKey(name: 'photo_url')
  final String? photoUrl;

  /// Hanya ada di response `/users/me` (Profile), tidak ada di
  /// Login/Register.
  @JsonKey(name: 'is_active')
  final bool? isActive;

  const UserModel({
    required this.id,
    required this.fullname,
    required this.email,
    required this.phone,
    required this.role,
    this.photoUrl,
    this.isActive,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  /// Konversi ke domain entity supaya layer presentation tidak
  /// bergantung pada struktur JSON dari API.
  UserEntity toEntity() {
    return UserEntity(
      id: id,
      fullname: fullname,
      email: email,
      phone: phone,
      role: role,
      photoUrl: photoUrl,
      isActive: isActive,
    );
  }

  /// Kebalikan dari [toEntity], dipakai saat menyimpan ulang [UserEntity]
  /// hasil update (Edit Profile / Upload Foto) ke secure storage supaya
  /// format JSON yang tersimpan tetap konsisten dengan response API.
  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      id: entity.id,
      fullname: entity.fullname,
      email: entity.email,
      phone: entity.phone,
      role: entity.role,
      photoUrl: entity.photoUrl,
      isActive: entity.isActive,
    );
  }
}
