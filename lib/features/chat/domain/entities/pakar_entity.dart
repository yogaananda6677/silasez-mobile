/// Data ringkas pakar, diambil dari `GET /users/pakar`.
/// Sengaja dipisah dari [UserEntity] milik fitur Auth karena response
/// endpoint ini tidak menyertakan `role` (selalu pakar) — beda bentuk
/// JSON dari `UserResponse` login/profile.
class PakarEntity {
  final String id;
  final String fullname;
  final String email;
  final String? phone;
  final String? photoUrl;

  const PakarEntity({
    required this.id,
    required this.fullname,
    required this.email,
    this.phone,
    this.photoUrl,
  });
}
