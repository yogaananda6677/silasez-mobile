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
  final String? peternakPhotoUrl;
  final String? peternakName;
  final String? pakarName;
  final int unreadCount;
  final String? lastMessageSenderId;
  final bool? lastMessageIsRead;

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
    this.peternakPhotoUrl,
    this.peternakName,
    this.pakarName,
    this.unreadCount = 0,
    this.lastMessageSenderId,
    this.lastMessageIsRead,
  });

  /// Judul yang ditampilkan di list & AppBar percakapan.
  String get displayTitle => isAi ? 'AI Assistant' : (title ?? 'Pakar');

  String displayTitleFor(String? role) {
    if (isAi) return 'AI Assistant';
    return role == 'pakar'
        ? (peternakName ?? title ?? 'Peternak')
        : (pakarName ?? title ?? 'Pakar');
  }

  String? photoUrlFor(String? role) {
    if (isAi) return null;
    return role == 'pakar' ? peternakPhotoUrl : photoUrl;
  }
}
