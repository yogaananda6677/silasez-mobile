class ChatRoomEntity {
  final String id;
  final String peternakId;
  final String? pakarId;
  final String? title;
  final bool isAi;
  final bool isClosed;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final DateTime createdAt;

  /// Foto profil lawan bicara (pakar). Null untuk room AI, atau kalau
  /// pakar belum upload foto (lihat [PakarEntity.photoUrl] & backend
  /// `User.photo_url`) — [ChatRoomTile] akan fallback ke ikon default.
  final String? photoUrl;

  const ChatRoomEntity({
    required this.id,
    required this.peternakId,
    required this.pakarId,
    required this.title,
    required this.isAi,
    required this.isClosed,
    required this.lastMessage,
    required this.lastMessageAt,
    required this.createdAt,
    this.photoUrl,
  });

  /// Judul yang ditampilkan di list & AppBar percakapan.
  String get displayTitle => isAi ? 'AI Assistant' : (title ?? 'Pakar');
}